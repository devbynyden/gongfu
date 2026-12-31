// Bundle the production page into one portable HTML file for offline previews.
import { readFileSync,writeFileSync } from 'node:fs'
const read=path=>readFileSync('dist/client/'+path,'utf8')
const result=read('index.html')
  .replace(/<script type="module" crossorigin src="([^"]+)"><\/script>/,(_,path)=>'<script type="module">'+read(path).replaceAll('</script','<\\/script')+'</script>')
  .replace(/<link rel="stylesheet" crossorigin href="([^"]+)">/,(_,path)=>'<style>'+read(path)+'</style>')
  .replace(/<link rel="icon" href="[^"]+">/,'<link rel="icon" href="data:,">')
writeFileSync('dist/Gongfu.html',result)
