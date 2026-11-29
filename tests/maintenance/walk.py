"""Run under Python with lupa.lua51 installed, from any directory."""
import base64
import sys
import zlib
from pathlib import Path
from lupa.lua51 import LuaRuntime

ROOT = Path(sys.argv[1]).resolve()
def trial(case):
    lua=LuaRuntime(encoding=None,unpack_returned_tuples=True)
    g=lua.globals();g[b'root']=ROOT.as_posix().encode()
    g[b'py_decode']=base64.b64decode;g[b'py_inflate']=zlib.decompress
    lua.execute(b'''
    ns={};C_EncodingUtil={DecodeBase64=py_decode,DecompressString=function(s) return py_inflate(s) end}
    Enum={CompressionMethod={Zlib=1}}
    function load(p) assert(loadfile(root..'/'..p))('SendaFH',ns) end
    ''')
    for folder in ('SendaFH_Nav/Nav','SendaFH_Nav_EK','SendaFH_Nav_Kalimdor'):
     for p in sorted((ROOT/folder).glob('Nav*.lua')):g[b'load'](p.relative_to(ROOT).as_posix().encode())
    for _,d in g[b'SendaFHPathData'].items():d[b'partReady']=True

    return lua.execute(b"""
    local now,frames,errors=0,{},0
    GetTime=function() return now end
    geterrorhandler=function()return function() errors=errors+1 end end
    CreateFrame=function()
      local f={scripts={},visible=true}
      function f:Hide() self.visible=false end
      function f:Show() self.visible=true end
      function f:SetScript(k,fn) self.scripts[k]=fn end
      function f:RegisterEvent(k) self.event=k end
      function f:UnregisterEvent(k) self.event=nil end
      frames[#frames+1]=f;return f
    end
    for _,n in ipairs({'Costs','PathGrid','Path'}) do load('SendaFH_Nav/Routing/'..n..'.lua')end
    local mode=...
    local deadline=ns.PathGrid.Deadline;local fault=mode=='exception'
    ns.PathGrid.Deadline=function(v)
      if fault then fault=false;error('test slice error')end
      return deadline(v)
    end
    load('SendaFH_Nav/Routing/PathJobs.lua')
    local p=ns.Path;local callbacks,waiting,stale,first={},{},nil,true
    p.after=function(fn)
      if first and (mode=='lost' or mode=='late' or mode=='arm-error')then
        first=false
        if mode=='late' then stale=fn end
        if mode=='arm-error' then error('test timer error')end
      else waiting[#waiting+1]=fn end
    end
    local combat=mode=='combat'
    InCombatLockdown=function()return combat end
    local function ask(id)
      return p.Find(0,{x=-8949,y=-132,z=83},{x=-9465,y=16,z=56},function(points,reason)
        assert(not callbacks[id],'duplicate callback')
        callbacks[id]=points and #points>1 and 'route' or reason
      end,{profile='Alliance'})
    end
    local ok,one=pcall(ask,1)
    if not ok then return 'timer-error' end
    local two=ask(2)
    for tick=1,600 do
      now=now+.05
      local pending=waiting;waiting={}
      for _,fn in ipairs(pending)do local success,msg=pcall(fn);if not success then errors=errors+1 end end
      if tick==28 and stale then stale()end
      if tick==30 and combat then combat=false;for _,f in ipairs(frames)do if f.event then f.scripts.OnEvent(f)end end end
      for _,f in ipairs(frames)do if f.visible and f.scripts.OnUpdate then f.scripts.OnUpdate(f,.05)end end
      if callbacks[1] and callbacks[2] and tick>32 then break end
    end
    for _,f in ipairs(frames)do if f.scripts.OnUpdate and f.visible then error('idle watchdog')end end
    return callbacks[1] or 'stalled',callbacks[2] or 'stalled',errors
    """,case.encode())

for case in ("normal","lost","late","arm-error","exception","combat"):
    result = trial(case)
    expected = (b"error" if case == "exception" else b"route",
                b"route", int(case in ("arm-error","exception")))
    assert result == expected, (case, result, expected)
    print(case, result)
