// Node 24. No live network or user data.
import assert from 'node:assert/strict';
import test from 'node:test';
globalThis.Deno = {serve() {}, env: {get: key => key === 'GROQ_MODEL' ? undefined : key === 'SUPABASE_URL' ? 'https://local.test' : 'fake'}};
const {handle} = await import('../supabase/functions/notebook-ai/index.ts');
const id = '12345678-1234-1234-1234-123456789abc';
const note = {id, title:'Trees',content:'A tree has one root.',category:'lectureNote',
  courses:{name:'Algorithms'}, attachment_path:'private.jpg'};
const request = (body, token = true) => handle(new Request('https://local.test', {
  method:'POST',headers:token ? {Authorization:'Bearer test'} : {}, body:JSON.stringify(body)
}));
const ask = {action:'ask',courseId:id,question:'How many roots?'};
function mock({notes=[note],sources=[1],status=200,auth=200}={}) {
  const calls=[];
  globalThis.fetch = async (url,options) => {
    calls.push({url,options});
    if (url.endsWith('/user')) return Response.json({id:'student'}, {status:auth});
    if (url.includes('/rest/')) return Response.json(notes);
    return Response.json({choices:[{message:{content:JSON.stringify({answer:'One',sources})}}]}, {status});
  };
  return calls;
}
test('missing or invalid session cannot read notes', async () => {
  const calls = mock({auth:401});
  assert.equal((await request(ask,false)).status,401);
  assert.equal((await request(ask)).status,401);
  assert.equal(calls.length,1);
});
test('course, user, token and source scope',async () => {
  const calls = mock();
  assert.deepEqual(await (await request(ask)).json(),{answer:'One',sources:[id]});
  const params = new URL(calls[1].url).searchParams;
  assert.equal(params.get('courses.user_id'),'eq.student');
  assert.equal(params.get('course_id'),'eq.'+id);
  assert.equal(calls[1].options.headers.authorization,'Bearer test');
  assert.ok(!calls[2].options.body.includes('private.jpg'));
  assert.ok(!calls[2].options.body.includes(id));
  const payload = JSON.parse(calls[2].options.body);
  assert.equal(payload.model, 'openai/gpt-oss-20b');
  assert.equal(payload.response_format.json_schema.strict, true);
});
test('distinguish Groq failures without returning private text', async () => {
  for (const [status, reason] of [[400,'groq_request'],[401,'groq_key'],[403,'groq_access'],[404,'groq_model'],[413,'groq_size'],[503,'groq_down']]) {
    mock();
    const stub = globalThis.fetch;
    globalThis.fetch = (url, options) => url.includes('api.groq.com')
      ? Response.json({error:{message:'private'}},{status}) : stub(url,options);
    assert.deepEqual(await (await request(ask)).json(),{error:reason,providerStatus:status});
  }
});
test('all courses, no data, no model call',async () => {
  const calls = mock({notes:[]});
  assert.deepEqual(await (await request({...ask,courseId:null})).json(),{answer:'',sources:[]});
  assert.ok(!calls[1].url.includes('course_id='));
  assert.equal(calls.length,2);
});
test('reject an invented source',async () => {
  mock({sources:[2]});
  assert.equal((await request(ask)).status,502);
});
test('rate limit and upstream failure',async () => {
  for (const status of [429,502]) {
    mock({status});
    assert.equal((await request(ask)).status,status);
  }
});
test('summary and organization read only the target entry',async () => {
  for (const action of ['summarize','organize']) {
    const calls = mock();
    assert.equal((await request({action,entryId:id})).status,200);
    assert.equal(new URL(calls[1].url).searchParams.get('id'),'eq.'+id);
    assert.equal(calls.length,3);
  }
});
test('invalid scope fails before database access',async () => {
  const calls = mock();
  assert.equal((await request({...ask,courseId:'bad'})).status,400);
  assert.equal(calls.length,0);
});
