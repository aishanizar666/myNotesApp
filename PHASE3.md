# Phase 3 | Notebook assistant

## Setup for the existing Phase 2 project

1. Check the courses and notes owner policies with two test accounts. Use only synthetic, non-sensitive notes.
2. Create a key at [Groq Console](https://console.groq.com/keys) using the free tier. Keep it out of Flutter, Git and screenshots.
3. In the same Supabase project as lib/main.dart, open Edge Functions and add GROQ_API_KEY under Secrets. The default model is openai/gpt-oss-20b. GROQ_MODEL optionally overrides it with a Groq chat model supporting JSON object mode.
4. The existing function is displayed as notebook-ai. Its URL ends in /functions/v1/super-handler. Flutter uses the URL slug super-handler in AiService.functionName. To update the function, deploy [this file](supabase/functions/notebook-ai/index.ts) in the existing dashboard editor. It uses the built-in SUPABASE_URL and SUPABASE_ANON_KEY. It validates the user through Auth and forwards the session token to PostgREST so table RLS applies. Never use a service role key in the app.
5. Run flutter pub get and flutter run. Sign in and open AI Assistant from the drawer or the sparkle icon on a course. Open an entry for Summarize or Organize. The app never sends image files. The selected text is sent to Groq only after a button press.

## Retrieval and limitations

For questions, the server considers up to 150 recent records in scope. It ranks keyword matches and date-related records, sends up to eight excerpts of 1,400 characters each, and maps numeric citations back to allowed note IDs. Older notes and text beyond those limits can be missed. Dates use UTC for the assistant's current day. A summary or organized draft uses one note of at most 12,000 characters. Review generated claims against the original sources. The server checks citation IDs, not factual accuracy.

## Reproducible local tests

Run flutter test and node --test test/notebook_ai_test.mjs (Node 24). The backend tests replace network calls with fixtures. They exercise the handler, not a deployed Supabase instance.

| Case | Expected | Local result |
|---|---|---|
| Missing or invalid session | 401 before notes query | Passed |
| Course scope and identity | User token and both filters applied, no image path sent | Passed |
| Groq errors | Distinguish invalid credentials, permissions, model, size and service errors | Passed. Six simulated HTTP error cases returned the expected categories without private text |
| Empty notebook across courses | Empty answer, no model call | Passed |
| Invalid citation | Reject out-of-range source | Passed |
| Provider unavailable or limited | 502 or 429 | Passed |
| Summary and organization | Read selected entry only, no server writes | Passed |
| Malformed course ID | 400 without database access | Passed |

## Flutter interaction tests

These results use a simulated assistant response in test/ai_screen_test.dart.

| Test | Expected | Actual |
|---|---|---|
| Open a cited note | Show the original entry | Entry Details opened for the selected source |
| Review a summary | Keep the original until Save | The editor displayed the draft and the stored text remained unchanged |
| Unknown source ID | Hide unsupported answer | The screen displayed the insufficient information message |
| Deployment and model errors | Show different messages | The UI distinguished a missing function, transport failure and Groq rejection |

## Manual tests on the running app

The project team used two courses. Mobile Development contained the State Management note. Database contained SQL Basics, which defined SQL as Structured Query Language. The results below summarize what the team observed.

| Test | Expected result | Actual result |
|---|---|---|
| Ask “What is a provider?” in Mobile Development | Explain Provider using a course note | The assistant described Provider as a Flutter state management solution and cited State Management. |
| Ask for the instructor's phone number | Report missing information | The assistant said there was not enough information and gave no phone number. |
| Ask “What does SQL stand for?” in Mobile Development | Exclude the Database notes | The assistant reported insufficient information. |
| Repeat the SQL question in All Courses | Find the answer in Database | The answer was Structured Query Language and cited SQL Basics. |
| Open the source for the Provider answer | Show the cited note | State Management opened in Mobile Development. |
| Summarize a long note and leave without saving | Show a shorter version and preserve the original | The summary was shorter. Reopening the note showed the original text. |
| Organize a note, review it and tap Save | Store the revised text only after approval | The assistant organized the text. The revised version was still there after reopening the note. |
| Disconnect the internet, ask a question, reconnect and retry | Stop loading, show an error and allow another request | An error appeared and the app remained responsive. The next request worked after reconnecting. |
