-- Exercise the real multipart stream and native session protocol; no accounts or external network.
local values,serial={},0
package.preload.json=function() return {
 encode=function(v) serial=serial+1; local key='json'..serial; values[key]=v; return key end,
 decode=function(v) assert(values[v], 'invalid json'); return values[v] end,
} end
local json=require('json')
package.preload.ltn12=function() return {source={string=function(value)
 local sent=false; return function() if not sent then sent=true; return value end end
end}} end
local timeout={block_timeout=17,total_timeout=29}
function timeout:set_timeout(a,b) self.block_timeout=a; self.total_timeout=b end
package.preload.socketutil=function() return timeout end
local responses,requests={},{}
package.preload['socket.http']=function() return {request=function(opts)
 assert(opts.redirect==false and opts.headers.Cookie==nil and opts.headers['x-auth-key']==nil)
 local body=''
 if opts.source then while true do local chunk,err=opts.source(); assert(not err); if not chunk then break end; body=body..chunk end end
 requests[#requests+1]={opts=opts,body=body}
 local response=table.remove(responses,1); assert(response,'unexpected request')
 if response.raise then error('transport failure') end
 if response.network then return nil,'aborted' end
 opts.sink(response.raw or json.encode(response.data)); return 1,response.code
end} end
local Client=require('api.bookorbitclient')
assert(Client.normalizeUrl('https://books.example/')=='https://books.example/api/v1')
assert(Client.normalizeUrl('http://100.64.1.2:3000/api/v1')=='http://100.64.1.2:3000/api/v1')
assert(not Client.normalizeUrl('http://public.example'))
assert(not Client.normalizeUrl('https://user:pass@books.example'))
assert(not Client.normalizeUrl('https://books.example/#fragment'))
local client=Client.new({server_url='https://books.example/api/v1'})
responses={{code=200,data={accessToken='access-one',refreshToken='refresh-one'}}}
assert(client:login('test-user','test-password'))
local login=values[requests[1].body]
assert(login.clientKind=='native' and login.username=='test-user' and login.password=='test-password')
assert(client.config.password==nil and client.config.access_token=='access-one')
responses={{code=401,data={}},{code=200,data={accessToken='access-two',refreshToken='refresh-two'}},
 {code=200,data={{id=1,name='Books',type='books'},{id=2,name='Podcasts',type='podcasts'}}}}
local libraries=assert(client:libraries()); assert(#libraries==1 and libraries[1].id==1)
assert(client.config.refresh_token=='refresh-two' and requests[4].opts.headers.Authorization=='Bearer access-two')
assert(requests[3].opts.headers.Authorization==nil)
assert(client.config.session_refreshed_at and not client.config.session_reauth_required)
local expiring=Client.new({server_url='https://books.example/api/v1',access_token='expired',refresh_token='refresh-valid'})
for _,response in ipairs({{network=true},{code=503,data={}}}) do
 responses={{code=401,data={}},response}
 local data,renew_err,code=expiring:authorized('GET','/auth/me')
 assert(not data and renew_err and code==(response.network and 0 or 503))
 assert(not expiring.config.session_reauth_required)
end
responses={{code=401,data={}},{code=401,data={message='private'}}}
local data,renew_err,code=expiring:authorized('GET','/auth/me')
assert(not data and code==401 and expiring.config.session_reauth_required)
assert(not renew_err:find('private',1,true))
responses={{code=200,data={accessToken='new-access',refreshToken='new-refresh'}}}
assert(expiring:login('test-user','test-password'))
assert(requests[#requests].opts.headers.Authorization==nil)
assert(not expiring.config.session_reauth_required and not expiring.config.session_error)
assert(expiring.config.refresh_token=='new-refresh' and expiring.config.session_refreshed_at)
responses={{code=200,data={}}}
local renewed,_,bad_code=expiring:refresh()
assert(not renewed and bad_code==0) -- malformed renewal is retryable, not a rejected login
local path=os.tmpname()..'.epub'; local f=assert(io.open(path,'wb')); f:write('PK\3\4',string.rep('book-content',20000)); f:close()
client.config.library_id=1
responses={{code=201,data={bookId=123}}}
local uploaded=assert(client:upload(path)); assert(uploaded.bookId==123)
local upload=requests[#requests]
assert(upload.opts.url=='https://books.example/api/v1/libraries/1/upload')
assert(tonumber(upload.opts.headers['Content-Length'])==#upload.body)
assert(upload.body:find('name="file"',1,true) and upload.body:find('PK\3\4',1,true))
assert(upload.body:match('\r\n%-%-[^\r]+%-%-\r\n$'))
responses={{network=true}}
local result,err,uncertain=client:upload(path); assert(not result and uncertain)
responses={{code=409,data={message='private server details'}}}
result,err,uncertain=client:upload(path); assert(not result and not uncertain and not err:find('private server',1,true))
responses={{code=200,raw='<html>sign-in page</html>'}}
result,err,uncertain=client:upload(path); assert(not result and err and uncertain==true)
responses={{raise=true}}
assert(not client:request('GET','/auth/me'))
assert(timeout.block_timeout==17 and timeout.total_timeout==29)
os.remove(path)
print('PASS: BookOrbit native login/rotation, origin restrictions, streamed multipart bytes/length, response/error handling, timeout restoration')

local before = #requests
assert(not client:relatedBooks("../bad") and #requests == before)
responses={{code=200,data={enabled=true,sources={"goodreads"}}}, {code=200,data={outcome="ok",suggestions={
 {title="Outside",authors={"Author"},links={{source="goodreads"}}},
 {title="Disabled source",authors={},links={{source="audible"}}},
}}}}
local related=assert(client:relatedBooks(123))
assert(#related==1 and related[1].title=="Outside" and related[1].sources[1]=="goodreads")
assert(requests[#requests].opts.method=="GET" and requests[#requests].opts.url:match("/discover/books/123$"))
responses={{code=401,data={}}}
local token=client.config.refresh_token
assert(not client:relatedBooks(123))
assert(client.config.refresh_token==token and #responses==0)
assert(requests[#requests].opts.url:match("/discover/status$"))
responses={{code=200,data={enabled=false}}}
assert(not client:relatedBooks(123))
print("PASS: related books uses configured sources, read-only endpoints and never rotates sessions")

responses={{code=200,data={ready=true}}, {code=201,data={connections={
 {provenance="ai-interpretation",mode="unexpected",reason="A contrasting perspective.",book={id=19,title="Owned",authors={"Writer"},links={}}},
 {provenance="unverified",reason="Do not trust",book={title="Unverified"}},
}}}}
local ai_books=assert(client:analyzeRelatedBooks(123))
assert(#ai_books==1 and ai_books[1].ai and ai_books[1].mode=="Unexpected" and ai_books[1].book_id==19)
local ai_request=requests[#requests]
assert(ai_request.opts.method=="POST" and ai_request.opts.url:match("/library%-map/analysis$"))
assert(values[ai_request.body].consent==true and values[ai_request.body].bookId==123)
assert(timeout.block_timeout==17 and timeout.total_timeout==29)
responses={{code=200,data={ready=false,reason="disabled"}}}
assert(not client:analyzeRelatedBooks(123))
print("PASS: AI reader analysis uses explicit consent, verified connections and preserves owned-book IDs and timeout settings")
