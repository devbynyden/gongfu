import teaImage from './art/tea.webp?inline'
import React,{useEffect,useRef} from 'react'

// Artwork coordinates are in the 1536 by 1024 master. The front rim
// occludes the rising ellipse and the tilted lid occludes its far edge.
function paint(c,level,time){
  c.clearRect(0,0,580,320)
  if(level<=0)return
  c.save()
  c.translate(-460,-220)
  c.beginPath()
  c.moveTo(550,488)
  c.quadraticCurveTo(562,469,609,464)
  c.bezierCurveTo(594,505,765,480,837,453)
  c.quadraticCurveTo(963,460,967,488)
  c.bezierCurveTo(956,536,563,536,550,488)
  c.clip()
  const y=561-61*level
  const tea=c.createRadialGradient(765,y-15,0,765,y-15,200)
  ;['#391202','#7d2901','#cc5906','#ffaf3d'].forEach((color,i)=>tea.addColorStop([0,.66,.94,1][i],color))
  c.beginPath()
  c.ellipse(758,y,156+23*level,34,0,0,Math.PI*2)
  c.fillStyle=tea
  c.fill()
  c.clip()
  c.strokeStyle='#ffce79'
  c.lineWidth=3
  c.stroke()
  for(let i=0;i<5;i++){
    c.beginPath()
    c.ellipse(735,y-4,100+i*9,13+i*2,0,.63,2.95)
    c.strokeStyle='rgba(255,194,81,'+(0.13+i*.08)+')'
    c.lineWidth=i===4?3:1
    c.stroke()
  }
  c.restore()
  // Wind shifts each translucent strand as it rises.
  c.save()
  c.globalCompositeOperation='lighter'
  for(let i=0;i<36;i++){
    c.beginPath()
    for(let j=0;j<=80;j++){
      const u=j/80
      const x=161+Math.cos(i)*8-64*u+u*24*Math.sin(i*.22)+
        (10+u*32)*Math.sin(10*u-time+i*.045)+16*Math.sin(u*6-time*.6)
      c.lineTo(x,275-u*230)
    }
    const vapor=c.createLinearGradient(0,45,0,275)
    vapor.addColorStop(0,'transparent')
    vapor.addColorStop(.58,'rgba(255,229,199,.052)')
    vapor.addColorStop(1,'transparent')
    c.globalAlpha=level*level
    c.strokeStyle=vapor
    c.lineWidth=2+i%8
    c.stroke()
  }
  c.restore()
}
export function Brew({children}){
  const scene=useRef(),canvas=useRef(),toggle=useRef()
  useEffect(()=>{
    const root=scene.current,ctx=canvas.current.getContext('2d')
    const reduce=matchMedia('(prefers-reduced-motion: reduce)')
    let level=0,target=0,frame=0,last=-100,visible=true
    function tick(now){
      frame=0
      if(!visible||document.hidden)return
      if(now-last>=32){
        last=now
        level=reduce.matches||Math.abs(target-level)<.002?target:level+(target-level)*.23
        paint(ctx,level,now*.0015)
      }
      if(level!==target||(!reduce.matches&&level>.01))start()
    }
    function start(){if(!frame)frame=requestAnimationFrame(tick)}
    function scroll(){
      const box=root.getBoundingClientRect()
      visible=box.bottom>0&&box.top<innerHeight
      target=reduce.matches?1:Math.max(0,Math.min(1,-box.top/(box.height*.38)))
      start()
    }
    toggle.current=()=>{target=target>.5?0:1;start()}
    scroll()
    window.addEventListener('scroll',scroll)
    window.addEventListener('resize',scroll)
    document.addEventListener('visibilitychange',start)
    reduce.addEventListener('change',scroll)
    return ()=>{
      cancelAnimationFrame(frame)
      window.removeEventListener('scroll',scroll)
      window.removeEventListener('resize',scroll)
      document.removeEventListener('visibilitychange',start)
      reduce.removeEventListener('change',scroll)
    }
  },[])
  return <section ref={scene} className="story"><div className="hero">
    <div className="scene"><img src={teaImage} alt="A porcelain gaiwan in front of misty mountains" fetchPriority="high"/>
    <canvas ref={canvas} width="580" height="320"/>
    <button className="cup" aria-label="Fill or empty the gaiwan" onClick={()=>toggle.current()}/></div>
    {children}
  </div></section>
}
