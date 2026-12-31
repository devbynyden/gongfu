import preview from './art/gongfu-preview.webp?inline'
import guide from './art/guide.webp?inline'
import icon from './art/gongfu.webp?inline'
import barOff from './art/bar-off.png?inline'
import barOn from './art/bar-on.png?inline'
import React,{useEffect,useState} from 'react'
import {FaApple} from 'react-icons/fa'
import {FiArrowDown,FiArrowUpRight,FiWifi,FiBatteryCharging,FiChevronRight,FiChevronLeft,FiCheck} from 'react-icons/fi'
import {Brew} from './Brew'
const git='https://github.com/devbynyden/gongfu'
const zip=git+'/releases/download/v1.2.2/Gongfu-1.2.2-macOS-universal.zip'
function Download(){return <a className="download" href={zip}><FaApple/> Download for Mac</a>}
function Demo(){
  const [session,start]=useState(null)
  const [page,show]=useState('main')
  const [limit,protect]=useState(20)
  const [display,toggle]=useState(false)
  const [login,enable]=useState(false)
  const [remaining,count]=useState(0)
  function brew(minutes){
    count(minutes*60)
    start({minutes,end:Date.now()+minutes*60000})
    show('main')
  }
  useEffect(()=>{
    if(!session?.minutes)return
    const id=setInterval(()=>{
      const left=Math.ceil((session.end-Date.now())/1000)
      if(left<=0)start(null)
      else count(left)
    },1000)
    return ()=>clearInterval(id)
  },[session])
  const status=!session?'Off · Normal sleep':session.minutes?new Date(remaining*1000).toISOString().slice(11,19)+' remaining':'Awake indefinitely'
  return <section id="demo" className="split">
    <article><small>01 / Try it</small><h2>One click.<br/>One more steep.</h2>
    <p>Click the little gaiwan to keep your Mac awake. Click again to stop. Right-click for timers and battery protection.</p>
    <p className="muted">This is a demo. Your Mac can still nap.</p>
    <button className="under" onClick={()=>{start(null);show('main');toggle(false);enable(false);protect(20)}}>Reset demo</button></article>
    <div className="sim">
    <div className="bar"><button aria-label="Toggle demo session" aria-pressed={!!session} onClick={()=>{session?start(null):brew(0);show('main')}} onContextMenu={e=>{e.preventDefault();show(page==='main'?'hidden':'main')}}><img src={session?barOn:barOff} alt=""/></button><FiWifi/><FiBatteryCharging/>10:24</div>
    <div className="menu" hidden={page==='hidden'}>
    {page==='main'?<>
      <div role="status">{status}</div>
      <button onClick={()=>show('timer')}>Keep Awake For <FiChevronRight/></button><hr/>
      <button onClick={()=>show('battery')}>Battery Protection <FiChevronRight/></button>
      <button aria-pressed={display} onClick={()=>toggle(!display)}>Keep Display Awake {display&&<FiCheck/>}</button>
      <button aria-pressed={login} onClick={()=>enable(!login)}>Launch at Login {login&&<FiCheck/>}</button>
      <hr/><a href="#performance">About Gongfu</a>
      <button onClick={()=>{start(null);show('closed')}}>Quit demo</button>
    </>:page==='closed'?<button onClick={()=>show('main')}>Reopen demo</button>:<>
      <button onClick={()=>show('main')}><FiChevronLeft/> {page==='timer'?'Keep Awake For':'Battery Protection'}</button><hr/>
      {page==='timer'?[15,30,60,120,240,0].map(n=><button key={n} onClick={()=>brew(n)}>{!n?'Indefinitely':n<60?n+' Minutes':n/60+(n===60?' Hour':' Hours')}{session?.minutes===n&&<FiCheck/>}</button>):
      [10,15,20,25,30,40,50,0].map(n=><button key={n} onClick={()=>{protect(n);show('main')}}>{n?n+'%':'Off'}{limit===n&&<FiCheck/>}</button>)}
    </>}
    </div></div>
  </section>
}
export function App(){
 const [interactive,setInteractive]=useState(false)
 useEffect(()=>{setInteractive(true)},[])
 return <main className={interactive ? undefined : 'static'}>
  <Brew>
    <header><a className="brand" href="#"><img src={icon} alt=""/>Gongfu</a>
    <nav><a href="#demo">Try it</a><a href="#performance">Performance</a><a href="#install">Install</a><a href={git}>GitHub <FiArrowUpRight/></a></nav></header>
    <div className="title"><h1>Your Mac runs on tea.</h1><p>Keep your Mac awake with one click in the menu bar.</p></div>
    <div className="cta"><a className="hint" href="#demo"><FiArrowDown/>Scroll to steep or click the cup</a>
    <Download/><span>Free and open source　·　macOS 13+</span></div>
  </Brew>
  <Demo/>
  <section id="performance" className="split"><article><small>02 / Battery &amp; performance</small><h2>Let the screen sleep.</h2>
  <p>Gongfu uses macOS’s built-in <code>caffeinate</code> to prevent idle sleep. Your screen can still turn off by default. Keep the lid open while work is running.</p></article>
  <article><h3>20% battery protection</h3><p>On battery, Gongfu stops at 20% by default. Choose a different cutoff or run until you unplug.</p>
  <h3>11.2 MiB idle footprint</h3><p>One two-minute test of v1.2 recorded a median memory footprint of 11.2 MiB and 3.6 ms of CPU time. Results vary by Mac.</p>
  <p>Gongfu listens for power changes and schedules timer milestones. No constant polling.</p></article></section>
  <section id="install" className="split"><article><small>03 / Installation</small><h2>Your first brew.</h2>
  <ol><li><a href={zip}>Download the ZIP</a> and double-click to unzip.</li>
  <li>Quit any older copy. Drag Gongfu.app to Applications.</li>
  <li>Open Gongfu from Applications. Look for the gaiwan in the menu bar, then right-click to see the tea menu.</li></ol>
  <details><summary>Can’t verify the developer?</summary><p>Gongfu is locally signed and hasn’t been notarized by Apple. Only proceed for a verification warning if you trust the download. Stop if macOS reports malware, damage or harm.</p>
  <p>Dismiss the warning. In System Settings → Privacy &amp; Security, find Gongfu under Security. Click Open Anyway, authenticate and confirm Open.</p>
  <a href="https://support.apple.com/en-us/102445">Apple’s guide</a></details>
  <Download/><p className="muted">v1.2.2 · Apple silicon and Intel · <a href={git+'/releases/tag/v1.2.2'}>Checksum</a></p></article>
  <figure><div className="guide"><img src={guide} alt="The downloaded ZIP, Gongfu.app and the Applications folder"/><img className="guide-icon" src={icon} alt=""/></div><img src={preview} alt="Gongfu’s menu bar icon and right-click menu"/><figcaption>Gongfu’s menu bar and tea menu in v1.2.2.</figcaption></figure></section>
  <footer>Made with tea by bynyden.<a href={git}>GitHub <FiArrowUpRight/></a><a href={git+'/blob/main/LICENSE'}>MIT licence</a></footer>
 </main>
}
