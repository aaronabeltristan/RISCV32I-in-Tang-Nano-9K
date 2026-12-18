(function(){let e=document.createElement(`link`).relList;if(e&&e.supports&&e.supports(`modulepreload`))return;for(let e of document.querySelectorAll(`link[rel="modulepreload"]`))t(e);new MutationObserver(e=>{for(let n of e)if(n.type===`childList`)for(let e of n.addedNodes)e.tagName===`LINK`&&e.rel===`modulepreload`&&t(e)}).observe(document,{childList:!0,subtree:!0});function t(e){var t;if(e.ep)return;e.ep=!0;let n=(t={},e.integrity&&(t.integrity=e.integrity),e.referrerPolicy&&(t.referrerPolicy=e.referrerPolicy),t.credentials=e.crossOrigin===`use-credentials`?`include`:e.crossOrigin===`anonymous`?`omit`:`same-origin`,t);fetch(e.href,n)}})();function e(e){let t=[],n=0;for(let r of e.split(/\r?\n/)){let e=(r.split(`//`)[0]??``).trim();if(e!==``)for(let r of e.split(/\s+/)){if(r.startsWith(`@`)){n=parseInt(r.slice(1),16);continue}let e=r.replace(/^0x/i,``).replace(/_/g,``);if(!/^[0-9a-fA-F]+$/.test(e))throw Error(`hex: bad token "${r}"`);for(;t.length<n;)t.push(0);t[n]=parseInt(e,16)>>>0,n++}}return Uint32Array.from(t,e=>(e??0)>>>0)}function t(e,t){let n=32-t;return e<<n>>n}function n(e,t,n){let r=t-n+1;return e>>>n&(1<<r)-1}function r(e,r){let i=0;switch(r){case 0:i=t(n(e,31,20),12);break;case 1:i=t(n(e,31,25)<<5|n(e,11,7),12);break;case 2:i=t(n(e,31,31)<<12|n(e,7,7)<<11|n(e,30,25)<<5|n(e,11,8)<<1,13);break;case 3:i=t(n(e,31,31)<<20|n(e,19,12)<<12|n(e,20,20)<<11|n(e,30,21)<<1,21);break;case 4:i=e>>>12<<12;break;default:i=0}return i>>>0}var i={R:51,I_ALU:19,LOAD:3,STORE:35,BRANCH:99,JAL:111,JALR:103,LUI:55,AUIPC:23},a={I:0,S:1,B:2,J:3,U:4},o={PLUS4:0,TARGET:1,JALR:2},s=e=>`0x`+(e>>>0).toString(16),c=e=>`x`+e;function l(e,t){let n=e&127,i=e>>>7&31,o=e>>>12&7,l=e>>>15&31,u=e>>>20&31,d=e>>>25,f=r(e,a.I)|0,p=r(e,a.S)|0;switch(n){case 51:{let e={0:`add`,512:`sub`,1:`sll`,2:`slt`,3:`sltu`,4:`xor`,5:`srl`,517:`sra`,6:`or`,7:`and`}[(d===32?512:d===0?0:-1e3)+o];return e?`${e} ${c(i)}, ${c(l)}, ${c(u)}`:`unknown`}case 19:return o===1?d===0?`slli ${c(i)}, ${c(l)}, ${u}`:`unknown`:o===5?d===0?`srli ${c(i)}, ${c(l)}, ${u}`:d===32?`srai ${c(i)}, ${c(l)}, ${u}`:`unknown`:`${[`addi`,``,`slti`,`sltiu`,`xori`,``,`ori`,`andi`][o]??``} ${c(i)}, ${c(l)}, ${f}`;case 3:{let e=[`lb`,`lh`,`lw`,``,`lbu`,`lhu`,``,``][o]??``;return e?`${e} ${c(i)}, ${f}(${c(l)})`:`unknown`}case 35:{let e=[`sb`,`sh`,`sw`,``,``,``,``,``][o]??``;return e?`${e} ${c(u)}, ${p}(${c(l)})`:`unknown`}case 99:{let n=[`beq`,`bne`,``,``,`blt`,`bge`,`bltu`,`bgeu`][o]??``,i=t+r(e,a.B)>>>0;return n?`${n} ${c(l)}, ${c(u)}, ${s(i)}`:`unknown`}case 111:return`jal ${c(i)}, ${s(t+r(e,a.J)>>>0)}`;case 103:return o===0?`jalr ${c(i)}, ${f}(${c(l)})`:`unknown`;case 55:return`lui ${c(i)}, ${s(e>>>12)}`;case 23:return`auipc ${c(i)}, ${s(e>>>12)}`;case 15:return`fence`;case 115:return e===115?`ecall`:e===1048691?`ebreak`:`unknown (system)`;default:return`unknown`}}var u=1024,d={zero:0,ra:1,sp:2,gp:3,tp:4,t0:5,t1:6,t2:7,s0:8,fp:8,s1:9,a0:10,a1:11,a2:12,a3:13,a4:14,a5:15,a6:16,a7:17,s2:18,s3:19,s4:20,s5:21,s6:22,s7:23,s8:24,s9:25,s10:26,s11:27,t3:28,t4:29,t5:30,t6:31},f=class extends Error{},p=e=>{throw new f(e)};function m(e){let t=!1;for(let n=0;n<e.length;n++){let r=e[n];if(r===`'`&&e[n-1]!==`\\`&&(t=!t),!t&&(r===`#`||r===`/`&&e[n+1]===`/`))return e.slice(0,n)}return e}function h(e){let t=[],n=``,r=0,i=!1;for(let a=0;a<e.length;a++){let o=e[a];o===`'`&&e[a-1]!==`\\`&&(i=!i),!i&&o===`(`&&r++,!i&&o===`)`&&r--,!i&&r===0&&o===`,`?(t.push(n.trim()),n=``):n+=o}return n.trim()!==``&&t.push(n.trim()),t}function g(e,t,n=!1){let r=e.trim();r===``&&p(`missing value`);let i=0,a=!1,o=()=>{for(;r[i]===` `;)i++;if(r[i]===`-`)return i++,-o();if(r[i]===`+`)return i++,o();if(r[i]===`(`){i++;let e=s();for(;r[i]===` `;)i++;return r[i]!==`)`&&p(`missing ) in "${r}"`),i++,e}if(r.startsWith(`%hi(`,i)||r.startsWith(`%lo(`,i)){let e=r[i+1]===`h`;i+=4;let t=s();return r[i]!==`)`&&p(`missing ) in "${r}"`),i++,e?t+2048>>>12&0xfffff:(t&4095)<<20>>20}if(r[i]===`'`){let e=r[i+1],t=3;if(e===`\\`){let n=r[i+2];(e=n===void 0?void 0:{n:`
`,r:`\r`,t:`	`,0:`\0`,"\\":`\\`,"'":`'`,'"':`"`}[n])===void 0&&p(`bad escape in ${r}`),t=4}return(r[i+t-1]!==`'`||e===void 0)&&p(`bad character literal in ${r}`),i+=t,e.charCodeAt(0)}let e=/^(0x[0-9a-fA-F_]+|0b[01_]+|[0-9]+|[A-Za-z_.$][A-Za-z0-9_.$]*)/.exec(r.slice(i));e||p(`bad value "${r}"`);let c=e[0];if(i+=c.length,/^[0-9]/.test(c)){let e=c.replace(/_/g,``);return e.startsWith(`0x`)||e.startsWith(`0X`)?parseInt(e.slice(2),16):e.startsWith(`0b`)?parseInt(e.slice(2),2):parseInt(e,10)}let l=t.get(c);if(l===void 0){if(n)return a=!0,0;p(`unknown symbol "${c}"`)}return l},s=()=>{let e=o();for(;;){for(;r[i]===` `;)i++;if(r[i]===`+`)i++,e+=o();else if(r[i]===`-`)i++,e-=o();else return e}},c=s();for(;r[i]===` `;)i++;return i<r.length&&p(`unexpected "${r.slice(i)}"`),a?null:c}function _(e){e===void 0&&p(`missing register`);let t=e.trim().toLowerCase(),n=/^x([0-9]|[12][0-9]|3[01])$/.exec(t);if(n)return Number(n[1]);let r=d[t];return r===void 0&&p(`"${e}" is not a register`),r}function v(e,t){e===void 0&&p(`missing memory operand`);let n=/^(.*)\(\s*([A-Za-z0-9]+)\s*\)$/.exec(e.trim());n||p(`expected offset(register), got "${e}"`);let r=n[1].trim();return{imm:r===``?0:g(r,t),rs:_(n[2])}}function y(e,t,n,r){return(!Number.isInteger(e)||e<t||e>n)&&p(`${r} ${e} out of range ${t} .. ${n}`),e}var b=(e,t,n,r,i,a)=>(e<<25|t<<20|n<<15|r<<12|i<<7|a)>>>0,x=(e,t,n,r,i)=>((y(e,-2048,2047,`immediate`)&4095)<<20|t<<15|n<<12|r<<7|i)>>>0,ee=(e,t,n,r)=>{let i=y(e,-2048,2047,`offset`)&4095;return(i>>>5<<25|t<<20|n<<15|r<<12|(i&31)<<7|35)>>>0},S=(e,t,n,r)=>{y(e,-4096,4094,`branch offset`),e&1&&p(`branch target must be even`);let i=e&8191;return((i>>>12&1)<<31|(i>>>5&63)<<25|n<<20|t<<15|r<<12|(i>>>1&15)<<8|(i>>>11&1)<<7|99)>>>0},C=(e,t,n)=>(y(e,-524288,0xfffff,`upper immediate`),((e&0xfffff)<<12|t<<7|n)>>>0),w=(e,t)=>{y(e,-1048576,0xffffe,`jump offset`),e&1&&p(`jump target must be even`);let n=e&2097151;return((n>>>20&1)<<31|(n>>>1&1023)<<21|(n>>>11&1)<<20|(n>>>12&255)<<12|t<<7|111)>>>0},te={add:[0,0],sub:[32,0],sll:[0,1],slt:[0,2],sltu:[0,3],xor:[0,4],srl:[0,5],sra:[32,5],or:[0,6],and:[0,7]},ne={addi:0,slti:2,sltiu:3,xori:4,ori:6,andi:7},re={slli:[0,1],srli:[0,5],srai:[32,5]},ie={lb:0,lh:1,lw:2,lbu:4,lhu:5},ae={sb:0,sh:1,sw:2},oe={beq:0,bne:1,blt:4,bge:5,bltu:6,bgeu:7};function se(e,t,n){if(e===`li`){let e=g(t[1]??``,n,!0);return e===null?2:function(e){let t=e|0;return t>=-2048&&t<=2047?1:t&4095?2:1}(e)}return e===`la`?2:e===`.word`?t.length:1}function ce(e,t,n,r,i){let a=e=>t[e]??p(`missing operand ${e+1}`),o=e=>g(a(e),r),s=e=>o(e)-n,c=n=>{t.length!==n&&p(`${e} takes ${n} operand${n===1?``:`s`}`)};if(e in te){c(3);let[n,r]=te[e];return[b(n,_(t[2]),_(t[1]),r,_(t[0]),51)]}if(e in ne)return c(3),[x(o(2),_(t[1]),ne[e],_(t[0]),19)];if(e in re){c(3);let[n,r]=re[e];return[b(n,y(o(2),0,31,`shift amount`),_(t[1]),r,_(t[0]),19)]}if(e in ie){c(2);let n=v(t[1],r);return[x(n.imm,n.rs,ie[e],_(t[0]),3)]}if(e in ae){c(2);let n=v(t[1],r);return[ee(n.imm,_(t[0]),n.rs,ae[e])]}if(e in oe)return c(3),[S(s(2),_(t[0]),_(t[1]),oe[e])];switch(e){case`lui`:return c(2),[C(o(1),_(t[0]),55)];case`auipc`:return c(2),[C(o(1),_(t[0]),23)];case`jal`:return t.length===1?[w(s(0),1)]:(c(2),[w(s(1),_(t[0]))]);case`jalr`:if(t.length===1)return[x(0,_(t[0]),0,1,103)];if(t.length===2){let e=v(t[1],r);return[x(e.imm,e.rs,0,_(t[0]),103)]}return c(3),[x(o(2),_(t[1]),0,_(t[0]),103)];case`fence`:return[0xff0000f];case`ecall`:return c(0),[115];case`ebreak`:return c(0),[1048691];case`nop`:return c(0),[x(0,0,0,0,19)];case`mv`:return c(2),[x(0,_(t[1]),0,_(t[0]),19)];case`not`:return c(2),[x(-1,_(t[1]),4,_(t[0]),19)];case`neg`:return c(2),[b(32,_(t[1]),0,0,_(t[0]),51)];case`seqz`:return c(2),[x(1,_(t[1]),3,_(t[0]),19)];case`snez`:return c(2),[b(0,_(t[1]),0,3,_(t[0]),51)];case`sltz`:return c(2),[b(0,0,_(t[1]),2,_(t[0]),51)];case`sgtz`:return c(2),[b(0,_(t[1]),0,2,_(t[0]),51)];case`beqz`:return c(2),[S(s(1),_(t[0]),0,0)];case`bnez`:return c(2),[S(s(1),_(t[0]),0,1)];case`blez`:return c(2),[S(s(1),0,_(t[0]),5)];case`bgez`:return c(2),[S(s(1),_(t[0]),0,5)];case`bltz`:return c(2),[S(s(1),_(t[0]),0,4)];case`bgtz`:return c(2),[S(s(1),0,_(t[0]),4)];case`bgt`:return c(3),[S(s(2),_(t[1]),_(t[0]),4)];case`ble`:return c(3),[S(s(2),_(t[1]),_(t[0]),5)];case`bgtu`:return c(3),[S(s(2),_(t[1]),_(t[0]),6)];case`bleu`:return c(3),[S(s(2),_(t[1]),_(t[0]),7)];case`j`:return c(1),[w(s(0),0)];case`jr`:return c(1),[x(0,_(t[0]),0,0,103)];case`ret`:return c(0),[x(0,1,0,0,103)];case`call`:return c(1),[w(s(0),1)];case`tail`:return c(1),[w(s(0),0)];case`li`:{c(2);let e=_(t[0]),n=o(1)|0,r=n+2048>>>12&0xfffff,a=(n&4095)<<20>>20;return i===1?n>=-2048&&n<=2047?[x(n,0,0,e,19)]:[C(r,e,55)]:[C(r,e,55),x(a,e,0,e,19)]}case`la`:{c(2);let e=_(t[0]),n=s(1),r=n+2048>>>12&0xfffff,i=(n&4095)<<20>>20;return[C(r,e,23),x(i,e,0,e,19)]}case`.word`:return t.map(e=>g(e,r)>>>0);default:return p(`unknown instruction "${e}"`)}}function le(e){let t=[],n=new Map,r=[],i=0;e.split(/\r?\n/).forEach((e,a)=>{let o=a+1;try{let t=m(e).trim();for(;;){let e=/^([A-Za-z_.$][A-Za-z0-9_.$]*)\s*:/.exec(t);if(!e)break;n.has(e[1])&&p(`"${e[1]}" is defined twice`),n.set(e[1],i),t=t.slice(e[0].length).trim()}if(t===``)return;let a=/^(\S+)\s*(.*)$/.exec(t),s=a[1].toLowerCase(),c=h(a[2]??``);if([`.text`,`.globl`,`.global`,`.section`,`.type`,`.size`,`.file`,`.option`].includes(s)){s===`.section`&&!/text/.test(c[0]??``)&&p(`only .text is supported (data memory cannot be preloaded)`);return}if((s===`.data`||s===`.bss`||s===`.rodata`)&&p(`${s} is not supported (data memory cannot be preloaded)`),s===`.equ`||s===`.set`){c.length!==2&&p(`${s} name, value`),n.set(c[0],g(c[1],n));return}s.startsWith(`.`)&&s!==`.word`&&p(`unsupported directive ${s}`);let l=se(s,c,n);r.push({line:o,mn:s,ops:c,addr:i,size:l}),i+=4*l}catch(e){if(e instanceof f)t.push({line:o,msg:e.message});else throw e}});let a=[],o=[];for(let e of r)try{let t=ce(e.mn,e.ops,e.addr,n,e.size);for(let n of t)a.push(n),o.push(e.line)}catch(n){if(n instanceof f){t.push({line:e.line,msg:n.message});for(let t=0;t<e.size;t++)a.push(0),o.push(e.line)}else throw n}return a.length>u&&t.push({line:0,msg:`program has ${a.length} words; instruction memory holds ${u}`}),t.sort((e,t)=>e.line-t.line),{words:Uint32Array.from(a),lines:o,errors:t}}function ue(e,t){let n=[];for(let r=0;r<e.length;r++){let i=(e[r]??0)>>>0,a=r*4,o=t(i,a),s=!1;try{let e=le(o);if(!(s=e.errors.length===0&&e.words.length===1&&e.words[0]===i)&&/^(b|jal )/.test(o)){let e=le(`nop
`.repeat(r)+o);s=e.errors.length===0&&e.words[r]===i}}catch{s=!1}let c=a.toString(16).padStart(3,`0`);n.push(s?`    ${o.padEnd(28)}# ${c}`:`    .word 0x${i.toString(16).padStart(8,`0`)}${` `.repeat(13)}# ${c}`)}return n.join(`
`)+`
`}function de(e){let t={ram:!1,gpio:!1,uart:!1,timer:!1};if(!(e>>>31))t.ram=!0;else switch(e>>>8&3){case 0:t.gpio=!0;break;case 1:t.uart=!0;break;case 2:t.timer=!0}return t}var et=12e6,tt=`http://www.w3.org/2000/svg`;function T(e,t={},n){let r=document.createElementNS(tt,e);for(let[e,n]of Object.entries(t))r.setAttribute(e,String(n));return n?.appendChild(r),r}function E(e){return e.trim().split(/\s+/).map(e=>{let[t,n]=e.split(`,`).map(Number);return[t??0,n??0]})}function nt(e){let{x:t,y:n,w:r,h:i}=e;return e.shape===`mux`?`${t},${n} ${t+r},${n+i*.12} ${t+r},${n+i*.88} ${t},${n+i}`:e.shape===`alu`?`${t},${n} ${t+r},${n+i*.2} ${t+r},${n+i*.8} ${t},${n+i} ${t},${n+i*.6} ${t+r*.2},${n+i*.5} ${t},${n+i*.4}`:null}function rt(e){let t=[];e.forEach((e,n)=>{let r=E(e.pts);for(let e=1;e<r.length;e++)t.push({a:r[e-1],b:r[e],w:n})});let n=new Map;for(let e of t)n.set(e.a.join(`,`),e.a),n.set(e.b.join(`,`),e.b);let r=[];for(let[e,i]of n.values()){let n=new Set,a=new Set;for(let r of t){let[t,o]=r.a,[s,c]=r.b,l=(s-t)*(i-o)-(c-o)*(e-t);if(Math.abs(l)>.01||e<Math.min(t,s)-.01||e>Math.max(t,s)+.01||i<Math.min(o,c)-.01||i>Math.max(o,c)+.01)continue;let u=(e,t)=>`${Math.sign(e)},${Math.sign(t)}`;(e!==t||i!==o)&&n.add(u(t-e,o-i)),(e!==s||i!==c)&&n.add(u(s-e,c-i)),a.add(r.w)}n.size>=3&&r.push({x:e,y:i,wires:[...a]})}return r}var it=class{svg;wireEls=[];blockEls=[];dotEls=[];selected=null;def;constructor(e,t){this.def=e;let n=T(`svg`,{viewBox:`0 0 ${e.width} ${e.height}`,class:`schem`});this.svg=n,T(`path`,{d:`M0,1 L10,5 L0,9 z`,fill:`context-stroke`},T(`marker`,{id:`arrow`,viewBox:`0 0 10 10`,refX:9,refY:5,markerWidth:7,markerHeight:7,orient:`auto-start-reverse`},T(`defs`,{},n)));let r=T(`g`,{},n);for(let n of e.blocks){let e=T(`g`,{class:`blk k-${n.kind}`,"data-id":n.id},r),i=nt(n);i?T(`polygon`,{points:i,class:`body`},e):T(`rect`,{x:n.x,y:n.y,width:n.w,height:n.h,rx:n.kind===`group`?10:6,class:`body`},e);let a=n.x+n.w/2,o=n.kind===`group`?n.y+16:n.kind===`pin`?n.y+n.h/2+5:n.shape===`alu`?n.y+n.h/2-10:n.y+24,s=n.tpos?T(`text`,{x:n.tpos[0],y:n.tpos[1],class:`btitle small`,"text-anchor":n.tpos[2]},e):T(`text`,{x:n.kind===`group`?n.x+10:a,y:o,class:`btitle`,"text-anchor":n.kind===`group`?`start`:`middle`},e);s.textContent=n.title;let c=o+18;for(let t of n.sub??[]){let n=T(`text`,{x:a,y:c,class:`bsub`,"text-anchor":`middle`},e);n.textContent=t,c+=16}let l=[];if(n.live)for(let t=0;t<4;t++)l.push(T(`text`,{x:a,y:c+4+t*19,class:`blive`,"text-anchor":`middle`},e));for(let t of n.ports??[]){let n=T(`text`,{x:t.x,y:t.y,class:`port`,"text-anchor":t.anchor??`start`},e);n.textContent=t.text}n.kind!==`group`&&e.addEventListener(`click`,()=>{this.selected?.classList.remove(`sel`),e.classList.add(`sel`),this.selected=e,t(n.id)}),this.blockEls.push({b:n,g:e,live:l,wires:[]})}let i=T(`g`,{class:`wires-base`},n),a=T(`g`,{class:`wires-active`},n),o=T(`g`,{class:`labels`},n);for(let t of e.wires){let r=E(t.pts),[s,c]=r[r.length-1],l=e.blocks.some(e=>e.kind!==`group`&&s>=e.x-4&&s<=e.x+e.w+4&&c>=e.y-4&&c<=e.y+e.h+4)?{"marker-end":`url(#arrow)`}:{};T(`polyline`,{points:t.pts,class:`wbase${t.ctl?` ctl`:``}`,...l},i);let u=T(`g`,{class:`wire${t.ctl?` ctl`:``}${t.state?` state`:``}`},a);T(`polyline`,{points:t.pts,class:`wline`,...l},u),T(`polyline`,{points:t.pts,class:`wflow`},u);let d=T(`title`,{},T(`polyline`,{points:t.pts,class:`whit`},n));d.textContent=t.name;let f=null,p=null;if(t.at){let n=t.stub?st(t.pts,e.width):at(t.pts,e.width,t.lpos??.5);p=T(`rect`,{class:`wlabel-bg${t.ctl?` ctl`:``}`,rx:4,height:18,y:n.y-13},o),f=T(`text`,{x:n.x,y:n.y,class:`wlabel${t.ctl?` ctl`:``}`,"text-anchor":n.anchor},o)}this.wireEls.push({w:t,g:u,label:f,bg:p,title:d,text:``})}e.wires.forEach((e,t)=>{let n=E(e.pts);for(let[e,r]of[n[0],n[n.length-1]])for(let n of this.blockEls){let i=n.b;i.kind!==`group`&&e>=i.x-4&&e<=i.x+i.w+4&&r>=i.y-4&&r<=i.y+i.h+4&&!n.wires.includes(t)&&n.wires.push(t)}});for(let t of rt(e.wires))this.dotEls.push({el:T(`circle`,{cx:t.x,cy:t.y,r:3.5,class:`dot`},a),wires:t.wires});for(let t of e.notes??[]){let e=T(`text`,{x:t.x,y:t.y,class:t.cls??`note`,"text-anchor":t.anchor??`start`},n);e.textContent=t.text}}select(e){this.selected?.classList.remove(`sel`),this.selected=null;let t=this.blockEls.find(t=>t.b.id===e);t&&(t.g.classList.add(`sel`),this.selected=t.g)}update(e,t,n){let r=this.def;this.svg.classList.toggle(`nodim`,!n);let i=[];for(let n of this.wireEls){let r=n.w.on(t,e);i.push(r),n.g.classList.toggle(`on`,r);let a=n.w.val?n.w.val(e):``;if(n.title.textContent=a?`${n.w.name} = ${a}`:n.w.name,n.label&&n.bg){let e=r&&a?n.w.tag?`${n.w.tag} ${a}`:a:``;if(e!==n.text){n.text=e,n.label.textContent=e;let t=0,r=0;try{let e=n.label.getBBox();t=e.x,r=e.width}catch{r=e.length*8.2;let i=Number(n.label.getAttribute(`x`)),a=n.label.getAttribute(`text-anchor`);t=a===`middle`?i-r/2:a===`end`?i-r:i}n.bg.setAttribute(`x`,String(t-5)),n.bg.setAttribute(`width`,String(e?r+10:0))}}}for(let e of this.dotEls)e.el.classList.toggle(`on`,e.wires.some(e=>i[e]));for(let n of this.blockEls){if(n.b.kind===`group`)continue;let a=n.wires.filter(e=>!r.wires[e].state),o=n.wires.length>0?a.some(e=>i[e]):!n.b.on||n.b.on(t,e),s=!o&&n.wires.some(e=>i[e]&&r.wires[e].state);if(n.g.classList.toggle(`off`,!o&&!s),n.g.classList.toggle(`lit`,o),n.g.classList.toggle(`act`,s),n.b.live){let r=n.b.live(e,t);n.live.forEach((e,t)=>{e.textContent=r[t]??``})}}}};function at(e,t,n){let r=E(e),i=null;for(let e=1;e<r.length;e++){let[t,a]=r[e-1],[o,s]=r[e];a===s&&Math.abs(o-t)>(i?.len??0)&&(i={x:Math.min(t,o)+Math.abs(o-t)*n,y:a,len:Math.abs(o-t)})}if(i&&i.len>=40)return{x:i.x,y:i.y<30?i.y+22:i.y-9,anchor:`middle`};let a=r[0][1],o=r[0][0],s=0;for(let e=1;e<r.length;e++){let[t,n]=r[e-1],[i,c]=r[e];t===i&&Math.abs(c-n)>s&&(s=Math.abs(c-n),o=t,a=(n+c)/2)}let c=o+180<t;return{x:c?o+9:o-9,y:a+5,anchor:c?`start`:`end`}}var ot=62;function st(e,t){let n=E(e),[r,i]=n[0],[a,o]=n[1]??n[0],s=Math.min(Math.max(r,ot),t-ot);return r===a?o>i?{x:s,y:i-8,anchor:`middle`}:{x:s,y:i+19,anchor:`middle`}:a>r?{x:r-6,y:i+5,anchor:`end`}:{x:r+6,y:i+5,anchor:`start`}}function ct(e,t,n){let r=e=>e+t.reduce((t,[n,r])=>t+(e>n?r:0),0),i=e=>e+n.reduce((t,[n,r])=>t+(e>n?r:0),0),a=e=>e.trim().split(/\s+/).map(e=>{let[t,n]=e.split(`,`).map(Number);return`${r(t??0)},${i(n??0)}`}).join(` `),o=e=>{let t=e.trim().split(/\s+/).map(e=>e.split(`,`).map(Number)),n=t[t.length-1],a=r(n[0]??0),o=i(n[1]??0);return t.map(([e,t])=>`${a+(e??0)-(n[0]??0)},${o+(t??0)-(n[1]??0)}`).join(` `)};return{width:r(e.width),height:i(e.height),blocks:e.blocks.map(e=>({...e,x:r(e.x),y:i(e.y),w:r(e.x+e.w)-r(e.x),h:i(e.y+e.h)-i(e.y),ports:e.ports?.map(e=>({...e,x:r(e.x),y:i(e.y)})),tpos:e.tpos?[r(e.tpos[0]),i(e.tpos[1]),e.tpos[2]]:void 0})),wires:e.wires.map(e=>({...e,pts:e.stub?o(e.pts):a(e.pts),at:e.at?[r(e.at[0]),i(e.at[1])]:void 0})),notes:e.notes?.map(e=>({...e,x:r(e.x),y:i(e.y)}))}}var D=e=>(e>>>0).toString(16).padStart(8,`0`),O=e=>`0x`+D(e),k=(e,t)=>(e>>>0).toString(2).padStart(t,`0`),A=e=>e?`1`:`0`,j=[`ADD`,`SUB`,`AND`,`OR`,`XOR`,`SLT`,`SLTU`,`SLL`,`SRL`,`SRA`],lt=[`I`,`S`,`B`,`J`,`U`],ut=[`PC + 4`,`PC + imm`,`JALR`];function M(e){let t=de(e);return t.ram?`RAM`:t.gpio?`GPIO`:t.uart?`UART`:t.timer?`timer`:`unmapped`}var dt=ct({width:1600,height:800,blocks:[{id:`cu`,kind:`group`,x:500,y:20,w:950,h:165,title:`control unit (combinational)`},{id:`controller`,kind:`ctl`,x:520,y:50,w:220,h:110,title:`controller`,live:(e,t)=>[t.cls]},{id:`aludec`,kind:`ctl`,x:840,y:50,w:240,h:110,title:`alu_decoder`,live:(e,t)=>t.alu?[`alu_op = ${j[e.now.ctl.aluOp]??`?`}`]:[]},{id:`brlogic`,kind:`ctl`,x:1120,y:50,w:290,h:110,title:`branch_logic`,live:(e,t)=>t.rst?[]:[`pc_src = ${ut[e.now.pcSrc]??`?`}`,t.branch?e.now.pcSrc===1?`branch taken`:`branch not taken`:``]},{id:`pcmux`,kind:`comb`,shape:`mux`,x:46,y:300,w:46,h:170,title:`PC mux`,tpos:[69,490,`middle`],ports:[{x:50,y:334,text:`00`},{x:50,y:389,text:`01`},{x:50,y:444,text:`10`}]},{id:`pc`,kind:`seq`,x:125,y:355,w:90,h:60,title:`PC`,live:e=>[D(e.pc)]},{id:`imem`,kind:`mem`,x:270,y:300,w:160,h:170,title:`Instruction memory`,live:e=>[D(e.instruction),l(e.instruction,e.pc)]},{id:`add4`,kind:`comb`,x:270,y:540,w:100,h:40,title:`PC + 4`},{id:`addimm`,kind:`comb`,x:270,y:605,w:100,h:40,title:`PC + imm`},{id:`rf`,kind:`seq`,x:540,y:270,w:180,h:220,title:`Register file`,live:(e,t)=>[t.regWrite?`write x${e.now.rd}`:``],ports:[{x:546,y:304,text:`rs1`},{x:546,y:339,text:`rs2`},{x:546,y:414,text:`rd`},{x:546,y:459,text:`wdata`},{x:714,y:319,text:`rdata1`,anchor:`end`},{x:714,y:424,text:`rdata2`,anchor:`end`}]},{id:`imm`,kind:`comb`,x:540,y:525,w:180,h:65,title:`Imm generator`,live:(e,t)=>t.immUsed?[`${lt[e.now.ctl.immSrc]??`?`}: ${e.now.imm|0}`]:[]},{id:`amux`,kind:`comb`,shape:`mux`,x:785,y:255,w:40,h:120,title:`A mux`,tpos:[781,266,`end`],ports:[{x:793,y:284,text:`00`},{x:793,y:319,text:`01`},{x:793,y:354,text:`10`}]},{id:`bmux`,kind:`comb`,shape:`mux`,x:785,y:395,w:40,h:90,title:`B mux`,tpos:[781,392,`end`],ports:[{x:795,y:424,text:`0`},{x:795,y:464,text:`1`}]},{id:`alu`,kind:`comb`,shape:`alu`,x:875,y:270,w:105,h:220,title:`ALU`,live:(e,t)=>t.alu?[j[e.now.ctl.aluOp]??`?`]:[]},{id:`store`,kind:`comb`,x:1060,y:405,w:150,h:75,title:`store_unit`},{id:`load`,kind:`comb`,x:1060,y:515,w:150,h:75,title:`load_unit`},{id:`jmask`,kind:`comb`,x:1060,y:625,w:130,h:40,title:`jalr_mask`},{id:`dbus`,kind:`mem`,x:1270,y:280,w:140,h:330,title:`Data bus`,live:(e,t)=>t.mem?[`${t.load?`read`:`write`} ${M(e.now.dmemAddr)}`]:[],ports:[{x:1276,y:384,text:`addr`},{x:1276,y:429,text:`wdata`},{x:1276,y:464,text:`byte_en`},{x:1276,y:499,text:`re`},{x:1276,y:539,text:`rdata`}]},{id:`resmux`,kind:`comb`,shape:`mux`,x:1480,y:300,w:46,h:170,title:`result mux`,tpos:[1503,292,`middle`],ports:[{x:1484,y:334,text:`00`},{x:1484,y:389,text:`01`},{x:1484,y:444,text:`10`}]}],wires:[{name:`pc_mux_out (next PC)`,pts:`92,385 125,385`,on:e=>!e.rst,val:e=>O(e.now.pcMuxOut)},{name:`instruction_addr`,tag:`addr`,lpos:.23,pts:`101,385 101,500 350,500 350,470`,on:e=>!e.rst,val:e=>O(e.now.instructionAddr),at:[118,494]},{name:`pc_current`,pts:`215,385 240,385`,on:e=>e.pcPlus4||e.resPc4||e.pcTarget||e.aPc,val:e=>O(e.pc)},{name:`pc_current`,pts:`240,385 240,550 270,550`,on:e=>e.pcPlus4||e.resPc4,val:e=>O(e.pc)},{name:`pc_current`,pts:`240,385 240,615 270,615`,on:e=>e.pcTarget,val:e=>O(e.pc)},{name:`pc_current (A mux 10)`,tag:`PC`,pts:`240,385 240,218 760,218 760,350 785,350`,on:e=>e.aPc,val:e=>O(e.pc),at:[300,212]},{name:`instruction`,pts:`430,385 460,385`,on:e=>!e.rst,val:e=>O(e.instruction)},{name:`opcode`,tag:`opcode`,pts:`460,385 460,205 650,205 650,160`,on:e=>!e.rst,val:e=>k(e.instruction&127,7),at:[466,255]},{name:`funct3, funct7[5]`,tag:`funct3 f7`,pts:`650,205 950,205 950,160`,on:e=>e.alu,val:e=>`${k(e.instruction>>>12&7,3)} ${e.instruction>>>30&1}`,at:[700,199]},{name:`funct3`,tag:`funct3`,pts:`950,205 1300,205 1300,160`,on:e=>e.branch,val:e=>k(e.instruction>>>12&7,3),at:[1306,199]},{name:`rs1 = instr[19:15]`,tag:`rs1`,pts:`460,385 460,300 540,300`,on:e=>e.rs1,val:e=>`x${e.now.rs1}`,at:[466,294]},{name:`rs2 = instr[24:20]`,tag:`rs2`,pts:`460,385 460,335 540,335`,on:e=>e.rs2,val:e=>`x${e.now.rs2}`,at:[466,329]},{name:`rd = instr[11:7]`,tag:`rd`,pts:`460,385 460,410 540,410`,on:e=>e.regWrite,val:e=>`x${e.now.rd}`,at:[466,404]},{name:`instr[31:7]`,tag:`[31:7]`,pts:`460,385 460,557 540,557`,on:e=>e.immUsed,val:e=>D(e.instruction>>>7).slice(1),at:[466,551]},{name:`rdata1`,tag:`rdata1`,lpos:1/3,pts:`720,315 785,315`,on:e=>e.aRs1,val:e=>D(e.now.rdata1),at:[723,308]},{name:`rdata2`,tag:`rdata2`,pts:`720,420 745,420`,on:e=>e.bRs2||e.store,val:e=>D(e.now.rdata2),at:[723,414]},{name:`rdata2 (B mux 0)`,pts:`745,420 785,420`,on:e=>e.bRs2,val:e=>D(e.now.rdata2)},{name:`rdata2 (store data)`,tag:`store data`,pts:`745,420 745,512 1040,512 1040,425 1060,425`,on:e=>e.store,val:e=>O(e.now.rdata2),at:[880,528]},{name:`constant 0 (A mux 00)`,stub:!0,pts:`745,280 785,280`,on:e=>e.aZero,val:()=>`0`,at:[769,274]},{name:`imm32`,tag:`imm`,pts:`720,557 765,557 765,460 785,460`,on:e=>e.bImm,val:e=>D(e.now.imm),at:[723,551]},{name:`imm32 (to PC + imm)`,tag:`imm`,pts:`720,557 765,557 765,595 255,595 255,635 270,635`,on:e=>e.pcTarget,val:e=>D(e.now.imm),at:[723,551]},{name:`src_a_mux_out`,pts:`825,315 875,315`,on:e=>e.alu,val:e=>O(e.now.srcA)},{name:`src_b_mux_out`,pts:`825,440 875,440`,on:e=>e.alu,val:e=>O(e.now.srcB)},{name:`zero`,tag:`zero`,pts:`927,292 927,220 1200,220 1200,160`,on:e=>e.branch,val:e=>A(e.now.zero),at:[933,250]},{name:`alu_res`,pts:`980,380 1010,380`,on:e=>e.mem||e.resAlu||e.pcJalr,val:e=>O(e.now.aluRes)},{name:`alu_res (dmem_addr)`,tag:`addr`,lpos:.82,pts:`1010,380 1270,380`,on:e=>e.mem,val:e=>O(e.now.aluRes),at:[1080,374]},{name:`alu_res (result mux 00)`,tag:`alu_res`,pts:`1010,380 1010,250 1450,250 1450,330 1480,330`,on:e=>e.resAlu,val:e=>O(e.now.aluRes),at:[1100,244]},{name:`alu_res[1:0] (store lanes)`,tag:`[1:0]`,pts:`1010,380 1010,460 1060,460`,on:e=>e.store,val:e=>k(e.now.aluRes&3,2),at:[1015,454]},{name:`alu_res[1:0] (load select)`,tag:`[1:0]`,pts:`1010,380 1010,535 1060,535`,on:e=>e.load,val:e=>k(e.now.aluRes&3,2),at:[1015,529]},{name:`alu_res (JALR target)`,tag:`alu_res`,pts:`1010,380 1010,645 1060,645`,on:e=>e.pcJalr,val:e=>O(e.now.aluRes),at:[1004,641],anchor:`end`},{name:`dmem_wdata`,tag:`wdata`,pts:`1210,425 1270,425`,on:e=>e.store,val:e=>D(e.now.dmemWdata),at:[1212,419]},{name:`dmem_byte_en`,tag:`byte_en`,pts:`1210,460 1270,460`,on:e=>e.store,val:e=>k(e.now.dmemByteEn,4),at:[1218,454]},{name:`dmem_read (re)`,stub:!0,tag:`re`,pts:`1222,500 1270,500`,ctl:!0,on:e=>e.load,val:e=>A(e.now.dmemRead),at:[1222,494]},{name:`dmem_rdata`,tag:`rdata`,pts:`1270,535 1210,535`,on:e=>e.load,val:e=>D(e.now.dmemRdata),at:[1212,529]},{name:`load_data`,tag:`load_data`,pts:`1210,570 1240,570 1240,625 1440,625 1440,385 1480,385`,on:e=>e.resLoad,val:e=>O(e.now.loadData),at:[1250,619]},{name:`result (write-back)`,tag:`result`,pts:`1526,385 1560,385 1560,700 445,700 445,455 540,455`,on:e=>e.regWrite,val:e=>O(e.now.result),at:[1e3,694]},{name:`pc_plus4 (result mux 10)`,tag:`PC+4`,pts:`370,560 400,560 400,680 1460,680 1460,440 1480,440`,on:e=>e.resPc4,val:e=>O(e.now.pcPlus4),at:[800,674]},{name:`pc_plus4 (PC mux 00)`,tag:`PC+4`,pts:`370,560 400,560 400,740 12,740 12,330 46,330`,on:e=>e.pcPlus4,val:e=>O(e.now.pcPlus4),at:[200,734]},{name:`pc_plusimm (PC mux 01)`,tag:`PC+imm`,pts:`370,625 385,625 385,765 22,765 22,385 46,385`,on:e=>e.pcTarget,val:e=>O(e.now.pcPlusImm),at:[200,759]},{name:`jalr_out (PC mux 10)`,tag:`jalr_out`,pts:`1190,645 1220,645 1220,790 32,790 32,440 46,440`,on:e=>e.pcJalr,val:e=>O(e.now.jalrOut),at:[700,784]},{name:`pc_src`,tag:`pc_src`,lpos:.2,pts:`1265,50 1265,14 69,14 69,310`,ctl:!0,on:e=>!e.rst,val:e=>k(e.now.pcSrc,2),at:[300,11]},{name:`alu_kind`,tag:`alu_kind`,pts:`740,90 840,90`,ctl:!0,on:e=>e.alu,val:e=>k(e.now.ctl.aluKind,2),at:[746,84]},{name:`branch, jal, jalr`,pts:`740,135 755,135 755,175 1105,175 1105,135 1120,135`,ctl:!0,on:e=>!e.rst,lpos:.15,tag:`branch jal jalr`,val:e=>`${A(e.now.ctl.branch)} ${A(e.now.ctl.jal)} ${A(e.now.ctl.jalr)}`,at:[770,171]},{name:`reg_write & ~rst`,stub:!0,tag:`reg_write`,pts:`630,232 630,270`,ctl:!0,on:e=>e.regWrite,val:e=>A(e.now.regWriteEn),at:[636,248]},{name:`imm_src`,stub:!0,tag:`imm_src`,pts:`630,630 630,590`,ctl:!0,on:e=>e.immUsed,val:e=>k(e.now.ctl.immSrc,3),at:[636,630]},{name:`a_sel`,stub:!0,tag:`a_sel`,pts:`805,226 805,262`,ctl:!0,on:e=>e.alu,val:e=>k(e.now.ctl.aSel,2),at:[811,244]},{name:`alu_src`,stub:!0,tag:`alu_src`,pts:`805,520 805,480`,ctl:!0,on:e=>e.alu,val:e=>String(e.now.ctl.aluSrc),at:[811,500]},{name:`alu_op`,tag:`alu_op`,pts:`1000,160 1000,232 960,232 960,305.6`,ctl:!0,on:e=>e.alu,val:e=>k(e.now.ctl.aluOp,4),at:[966,250]},{name:`mem_write`,stub:!0,tag:`mem_write`,pts:`1100,360 1100,405`,ctl:!0,on:e=>e.store,val:e=>A(e.now.ctl.memWrite),at:[1094,356],anchor:`end`},{name:`funct3 (store)`,stub:!0,tag:`funct3`,pts:`1170,360 1170,405`,ctl:!0,on:e=>e.store,val:e=>k(e.now.ctl.funct3,3),at:[1176,356]},{name:`funct3 (load)`,stub:!0,tag:`funct3`,pts:`1200,622 1200,590`,ctl:!0,on:e=>e.load,val:e=>k(e.now.ctl.funct3,3),at:[1194,612],anchor:`end`},{name:`result_src`,stub:!0,tag:`result_src`,pts:`1503,500 1503,460`,ctl:!0,on:e=>e.regWrite,val:e=>k(e.now.ctl.resultSrc,2),at:[1497,505],anchor:`end`}]},[[0,15],[35,25],[100,50],[170,25],[250,50],[262,25],[350,60],[438,35],[445,55],[490,55],[528,20],[630,35],[740,135],[770,40],[850,80],[995,60],[1025,50],[1050,25],[1100,60],[1112,25],[1215,65],[1340,25],[1420,65],[1470,25]],[[0,25],[165,30],[195,45],[240,55],[495,45],[518,30],[600,30],[670,35],[720,35]]);function en(e,t){let n=t.now,r=n.ctl;switch(e){case`pc`:return{title:`PC (program_counter)`,rows:[[`pc_current`,O(t.pc)],[`next value (pc_mux_out)`,O(n.pcMuxOut)],[`rst`,A(t.rst)]]};case`pcmux`:return{title:`PC mux (mux3)`,rows:[[`00 pc_plus4`,O(n.pcPlus4)],[`01 pc_plusimm`,O(n.pcPlusImm)],[`10 jalr_out`,O(n.jalrOut)],[`pc_src`,`${k(n.pcSrc,2)}  ${ut[n.pcSrc]??``}`],[`pc_mux_out`,O(n.pcMuxOut)]]};case`imem`:return{title:`Instruction memory`,rows:[[`address (word)`,`${O(t.pc)}  [${t.pc>>>2&1023}]`],[`instruction`,O(t.instruction)],[`disassembly`,l(t.instruction,t.pc)],[`next fetch (instruction_addr)`,O(n.instructionAddr)]]};case`add4`:return{title:`PC + 4 adder`,rows:[[`pc_current`,O(t.pc)],[`pc_plus4`,O(n.pcPlus4)]]};case`addimm`:return{title:`PC + imm adder`,rows:[[`pc_current`,O(t.pc)],[`imm32`,O(n.imm)],[`pc_plusimm`,O(n.pcPlusImm)]]};case`rf`:return{title:`Register file`,rows:[[`rs1 -> rdata1`,`x${n.rs1} -> ${O(n.rdata1)}`],[`rs2 -> rdata2`,`x${n.rs2} -> ${O(n.rdata2)}`],[`rd`,`x${n.rd}`],[`wdata (result)`,O(n.result)],[`write enable`,A(n.regWriteEn&&n.rd!==0)+(n.regWriteEn&&n.rd===0?` (x0 ignored)`:``)]]};case`imm`:return{title:`Immediate generator`,rows:[[`instruction`,O(t.instruction)],[`imm_src`,`${k(r.immSrc,3)}  ${lt[r.immSrc]??``}-type`],[`imm32`,`${O(n.imm)}  (${n.imm|0})`]]};case`amux`:return{title:`A mux (mux3)`,rows:[[`00 constant`,`0`],[`01 rdata1`,O(n.rdata1)],[`10 pc_current`,O(t.pc)],[`a_sel`,k(r.aSel,2)],[`src_a_mux_out`,O(n.srcA)]]};case`bmux`:return{title:`B mux (mux2)`,rows:[[`0 rdata2`,O(n.rdata2)],[`1 imm32`,O(n.imm)],[`alu_src`,String(r.aluSrc)],[`src_b_mux_out`,O(n.srcB)]]};case`alu`:return{title:`ALU`,rows:[[`A`,`${O(n.srcA)}  (${n.srcA|0})`],[`B`,`${O(n.srcB)}  (${n.srcB|0})`],[`alu_op`,`${k(r.aluOp,4)}  ${j[r.aluOp]??``}`],[`alu_res`,`${O(n.aluRes)}  (${n.aluRes|0})`],[`zero`,A(n.zero)]]};case`store`:return{title:`store_unit`,rows:[[`store data (rdata2)`,O(n.rdata2)],[`addr[1:0]`,k(n.aluRes&3,2)],[`funct3`,k(r.funct3,3)],[`mem_write`,A(r.memWrite)],[`wdata`,O(n.dmemWdata)],[`byte_en`,k(n.dmemByteEn,4)]]};case`load`:return{title:`load_unit`,rows:[[`rdata`,O(n.dmemRdata)],[`addr[1:0]`,k(n.aluRes&3,2)],[`funct3`,k(r.funct3,3)],[`load_data`,`${O(n.loadData)}  (${n.loadData|0})`]]};case`jmask`:return{title:`jalr_mask`,rows:[[`alu_res`,O(n.aluRes)],[`jalr_out (bit 0 cleared)`,O(n.jalrOut)]]};case`dbus`:return{title:`Data bus port`,rows:[[`dmem_addr`,O(n.dmemAddr)],[`slave`,M(n.dmemAddr)],[`dmem_wdata`,O(n.dmemWdata)],[`dmem_byte_en`,k(n.dmemByteEn,4)],[`dmem_read`,A(n.dmemRead)],[`dmem_rdata`,O(n.dmemRdata)]]};case`resmux`:return{title:`Result mux (mux3)`,rows:[[`00 alu_res`,O(n.aluRes)],[`01 load_data`,O(n.loadData)],[`10 pc_plus4`,O(n.pcPlus4)],[`result_src`,k(r.resultSrc,2)],[`result`,O(n.result)]]};case`controller`:return{title:`controller (main decoder)`,rows:[[`opcode`,k(t.instruction&127,7)],[`reg_write`,A(r.regWrite)],[`imm_src`,k(r.immSrc,3)],[`alu_src`,String(r.aluSrc)],[`a_sel`,k(r.aSel,2)],[`alu_kind`,k(r.aluKind,2)],[`mem_write`,A(r.memWrite)],[`mem_read`,A(r.memRead)],[`result_src`,k(r.resultSrc,2)],[`branch / jal / jalr`,`${A(r.branch)} / ${A(r.jal)} / ${A(r.jalr)}`]]};case`aludec`:return{title:`alu_decoder`,rows:[[`alu_kind`,k(r.aluKind,2)],[`funct3`,k(r.funct3,3)],[`funct7[5] (instr[30])`,String(t.instruction>>>30&1)],[`opcode[5]`,String(t.instruction>>>5&1)],[`alu_op`,`${k(r.aluOp,4)}  ${j[r.aluOp]??``}`]]};case`brlogic`:return{title:`branch_logic`,rows:[[`branch / jal / jalr`,`${A(r.branch)} / ${A(r.jal)} / ${A(r.jalr)}`],[`zero`,A(n.zero)],[`funct3`,k(r.funct3,3)],[`pc_src`,`${k(n.pcSrc,2)}  ${ut[n.pcSrc]??``}`]]};default:return null}}var N=e=>(e>>>0).toString(16).padStart(8,`0`),P=e=>`0x`+N(e),F=(e,t)=>(e>>>0).toString(2).padStart(t,`0`),I=e=>e?`1`:`0`,L=()=>!0,tn=e=>e.now.dmemRead||e.now.dmemByteEn!==0,R=e=>(e.gpio.out&e.gpio.dir)>>>0,nn=[9600,19200,38400,57600,115200,230400,115200,115200],rn=[{id:`ram`,title:`data_memory`,sub:[`0x0000_0000`],y:100},{id:`gpio`,title:`gpio`,sub:[`0x8000_0000`],y:250},{id:`uart`,title:`uart`,sub:[`0x8000_0100`],y:400},{id:`timer`,title:`timer`,sub:[`0x8000_0200`],y:550}],z=ct({width:1460,height:760,blocks:[{id:`board`,kind:`group`,x:150,y:30,w:1110,h:710,title:`tang_nano_9k_top`},{id:`socg`,kind:`group`,x:310,y:60,w:790,h:670,title:`rv32i_soc`},{id:`clkpin`,kind:`pin`,x:20,y:80,w:110,h:26,title:`sys_clk  27 MHz`},{id:`rstpin`,kind:`pin`,x:20,y:250,w:110,h:26,title:`rst_n  (S1)`},{id:`pll`,kind:`comb`,x:170,y:60,w:120,h:70,title:`rPLL`,sub:[`27 -> 12 MHz`]},{id:`and`,kind:`comb`,x:170,y:230,w:120,h:60,title:`AND`},{id:`rsync`,kind:`seq`,x:330,y:230,w:140,h:60,title:`rst_synchronizer`,live:e=>[`rst = ${I(e.rst)}`]},{id:`core`,kind:`ctl`,x:330,y:330,w:180,h:200,title:`rv32i_core`,live:(e,t)=>[N(e.pc),t.cls]},{id:`imem`,kind:`mem`,x:330,y:600,w:180,h:110,title:`instruction_memory`,live:e=>[N(e.instruction)]},{id:`dec`,kind:`comb`,x:600,y:300,w:160,h:70,title:`bus_decoder`,live:(e,t)=>[[`ram`,`gpio`,`uart`,`timer`].filter(e=>t[e]).map(e=>e===`ram`?`RAM`:e).join(`, `)]},{id:`gate`,kind:`comb`,x:600,y:400,w:160,h:70,title:`bus_gate x 4`},{id:`rmux`,kind:`comb`,x:600,y:520,w:160,h:70,title:`bus_read_mux`},...rn.map(e=>({id:e.id,kind:`periph`,x:860,y:e.y,w:180,h:110,title:e.title,sub:[...e.sub]})),{id:`tri`,kind:`comb`,x:1110,y:140,w:120,h:220,title:`gpio_tristate`},{id:`segpin`,kind:`pin`,x:1280,y:150,w:165,h:26,title:`7-seg  gpio[19:8]`},{id:`tftpin`,kind:`pin`,x:1280,y:205,w:165,h:26,title:`TFT  gpio[29:24]`},{id:`ledpin`,kind:`pin`,x:1280,y:260,w:165,h:26,title:`LEDs  gpio[5:0]`},{id:`btnpin`,kind:`pin`,x:1280,y:320,w:165,h:26,title:`button  gpio[6]`},{id:`txpin`,kind:`pin`,x:1280,y:420,w:165,h:26,title:`uart_tx  pin 17`},{id:`rxpin`,kind:`pin`,x:1280,y:470,w:165,h:26,title:`uart_rx  pin 18`}],wires:[{name:`sys_clk`,pts:`130,93 170,93`,on:L},{name:`clk 12 MHz (to every block)`,pts:`290,93 310,93`,on:L,val:()=>`12 MHz`,at:[295,87]},{name:`lock`,pts:`230,130 230,230`,ctl:!0,on:e=>e.rst},{name:`rst_n`,pts:`130,263 170,263`,ctl:!0,on:e=>e.rst},{name:`rst_n & lock`,pts:`290,260 330,260`,ctl:!0,on:e=>e.rst},{name:`rst (sync)`,tag:`rst`,pts:`400,290 400,330`,ctl:!0,on:e=>e.rst,val:e=>I(e.rst),at:[406,314]},{name:`instruction_addr`,tag:`addr`,pts:`380,530 380,600`,on:L,val:e=>P(e.now.instructionAddr),at:[374,570],anchor:`end`},{name:`instruction`,tag:`instr`,pts:`460,600 460,530`,on:L,val:e=>P(e.instruction),at:[466,570]},{name:`dmem_addr, dmem_wdata`,tag:`addr`,pts:`510,335 600,335`,on:e=>e.mem,val:e=>tn(e)?N(e.now.dmemAddr):``,at:[516,329]},{name:`dmem_byte_en, dmem_read`,tag:`byte_en`,pts:`510,435 600,435`,on:e=>e.mem,val:e=>tn(e)?`${F(e.now.dmemByteEn,4)}  re ${I(e.now.dmemRead)}`:``,at:[516,429]},{name:`dmem_rdata`,tag:`rdata`,pts:`600,555 540,555 540,500 510,500`,on:e=>e.load,val:e=>e.now.dmemRead?N(e.now.dmemRdata):``,at:[544,549]},{name:`select (one-hot)`,pts:`680,370 680,400`,ctl:!0,on:e=>e.mem},{name:`select (read mux)`,pts:`760,335 780,335 780,540 760,540`,ctl:!0,on:e=>e.load},...rn.map(e=>({name:`${e.title}: sel, addr, wdata, byte_en, re`,pts:`760,435 820,435 820,${e.y+55} 860,${e.y+55}`,on:t=>t[e.id]})),...rn.map(e=>({name:`${e.title} rdata`,pts:`860,${e.y+85} 840,${e.y+85} 840,575 760,575`,on:t=>t.reads[e.id]})),{name:`gpio_out, gpio_oe`,state:!0,pts:`1040,285 1110,285`,on:(e,t)=>R(t)!==0,val:e=>N(R(e)),at:[1044,279]},{name:`gpio_in`,state:!0,pts:`1110,335 1040,335`,on:(e,t)=>t.gpio.button,val:e=>F(e.gpio.pads,7),at:[1044,329]},{name:`gpio_pad[5:0] (LEDs, on = 0)`,state:!0,pts:`1230,273 1280,273`,on:(e,t)=>!!(t.gpio.dir&63),val:e=>F(e.gpio.pads&63,6),at:[1232,267]},{name:`gpio_pad[6] (button, pressed = 0)`,state:!0,pts:`1280,333 1230,333`,on:(e,t)=>t.gpio.button,val:e=>I((e.gpio.pads>>>6&1)==1),at:[1234,327]},{name:`gpio_pad[19:8] (7-segment: segments a..dp, digit selects)`,state:!0,pts:`1230,163 1280,163`,on:(e,t)=>!!(R(t)&0xfff00),val:e=>`seg ${(R(e)>>>8&255).toString(16).padStart(2,`0`)} dig ${F(R(e)>>>16&15,4)}`,at:[1232,157]},{name:`gpio_pad[29:24] (TFT: BL RST DC CS MOSI SCK)`,state:!0,pts:`1230,218 1280,218`,on:(e,t)=>!!(R(t)&0x3f000000),val:e=>`TFT ${F(R(e)>>>24&63,6)}`,at:[1232,212]},{name:`uart_tx`,state:!0,pts:`1040,433 1280,433`,on:(e,t)=>t.uart.txBusy,val:()=>`sending`,at:[1150,427]},{name:`uart_rx`,state:!0,pts:`1280,483 1040,483`,on:(e,t)=>t.uart.rxBusy||t.uart.sendPending>0,val:()=>`receiving`,at:[1150,477]}]},[[75,55],[145,45],[300,60],[400,60],[520,60],[770,35],[850,35],[1070,60],[1170,45],[1255,120]],[[200,30],[295,35],[385,35],[505,35],[595,35]]);function an(e,t){let n=t.now,r=t.gpio,i=t.uart,a=t.timer;switch(e){case`ram`:{let e=t.dmem.filter(e=>e!==0).length,r=(n.dmemRead||n.dmemByteEn)&&M(n.dmemAddr)===`RAM`;return{title:`data_memory`,rows:[[`size`,`256 x 32 (1 KB)`],[`non-zero words`,String(e)],[`this cycle`,r?`${n.dmemRead?`read`:`write`} ${P(n.dmemAddr)}`:`no access`],[`contents`,`Data memory panel below`]]}}case`gpio`:return{title:`gpio`,rows:[[`OUT`,P(r.out)],[`DIR (1 = output)`,P(r.dir)],[`IN (after 2-FF sync)`,P(r.inSync)],[`pads`,P(r.pads)],[`LEDs on [5:0]`,F(r.leds,6)],[`button`,r.button?`pressed`:`released`]]};case`uart`:return{title:`uart`,rows:[[`STATUS TX_BUSY`,I(i.txBusy)],[`STATUS RX_VALID`,I(i.rxValid)],[`STATUS RX_OVERRUN`,I(i.rxOverrun)],[`DATA (last received)`,`0x`+(i.rxData&255).toString(16).padStart(2,`0`)],[`BAUD`,`${i.baud} = ${nn[i.baud&7]} baud, ${i.clksPerBit} clk/bit`],[`receiver busy`,I(i.rxBusy)],[`bytes waiting to send`,String(i.sendPending)]]};case`timer`:return{title:`timer`,rows:[[`CTRL (bit 0 = enable)`,P(a.ctrl)],[`COUNT`,`${P(a.count)}  (${a.count>>>0})`],[`CMP`,P(a.cmp)],[`PRESCALE`,P(a.prescale)],[`STATUS MATCH`,I(a.match)]]};case`dec`:return{title:`bus_decoder`,rows:[[`addr`,P(n.dmemAddr)],[`addr[31]`,String(n.dmemAddr>>>31)],[`addr[9:8]`,F(n.dmemAddr>>>8&3,2)],[`selected`,n.dmemRead||n.dmemByteEn?M(n.dmemAddr):`(no access)`]]};case`gate`:return{title:`bus_gate x 4`,rows:[[`byte_en`,F(n.dmemByteEn,4)],[`re`,I(n.dmemRead)],[`passed to`,n.dmemRead||n.dmemByteEn?M(n.dmemAddr):`nobody`]]};case`rmux`:return{title:`bus_read_mux`,rows:[[`selected`,M(n.dmemAddr)],[`m_rdata`,P(n.dmemRdata)]]};case`rsync`:return{title:`rst_synchronizer`,rows:[[`rst (sync)`,I(t.rst)]]};case`imem`:return{title:`instruction_memory`,rows:[[`address`,P(t.pc)],[`instruction`,P(t.instruction)],[`next address`,P(n.instructionAddr)]]};case`tri`:return{title:`gpio_tristate`,rows:[[`oe (DIR)`,P(r.dir)],[`out`,P(r.out)],[`pads`,P(r.pads)]]};case`segpin`:{let e=t.devices;if(!e.sevenSegOn)return{title:`7-segment display`,rows:[[`attached`,`no (Board panel)`]]};let n=[0,1,2,3].map(t=>{let n=`abcdefg.`.split(``).filter((n,r)=>(e.seg[t*8+r]??0)>.02).join(` `);return[`DIG${t}`,n||`off`]});return n.push([`segments [15:8]`,F(R(t)>>>8&255,8)],[`digit selects [19:16]`,F(R(t)>>>16&15,4)]),{title:`7-segment display (common cathode)`,rows:n}}case`tftpin`:{let e=t.devices;if(!e.tftOn)return{title:`ST7735 TFT`,rows:[[`attached`,`no (Board panel)`]]};let n=R(t)>>>24&63;return{title:`ST7735 TFT 128 x 160`,rows:[[`status`,e.tftStatus],[`bytes received`,e.tftBytes.toLocaleString(`en-US`)],[`SCK / MOSI / CS`,`${n&1} / ${n>>>1&1} / ${n>>>2&1}`],[`DC / RST / BL`,`${n>>>3&1} / ${n>>>4&1} / ${n>>>5&1}`]]}}default:return null}}function on(e){switch(e){case i.R:return`R-type`;case i.I_ALU:return`I-type ALU`;case i.LOAD:return`load`;case i.STORE:return`store`;case i.BRANCH:return`branch`;case i.JAL:return`JAL`;case i.JALR:return`JALR`;case i.LUI:return`LUI`;case i.AUIPC:return`AUIPC`;case 15:return`FENCE (no-op)`;case 115:return`SYSTEM (no-op)`;default:return`invalid (no-op)`}}function sn(e){let t=e.now,n=e.instruction&127,r=e.rst,a=e=>!r&&n===e,s=t.regWriteEn&&t.rd!==0,c=a(i.R)&&s,l=a(i.I_ALU)&&s,u=a(i.LUI)&&s,d=a(i.AUIPC)&&s,f=a(i.LOAD),p=a(i.STORE),m=a(i.BRANCH),h=a(i.JAL),g=a(i.JALR),_=t.dmemRead,v=t.dmemByteEn!==0,y=_||v,b=de(t.dmemAddr),x=s,ee=!r&&t.pcSrc===o.TARGET,S=l||f||p||g||u||d;return{rst:r,cls:r?`reset`:on(n),rs1:c||l||f||p||m||g,rs2:c||p||m,imm:l||f||p||m||h||g||u||d,immUsed:S||ee,alu:c||l||f||p||m||g||u||d,aRs1:c||l||f||p||m||g,aPc:d,aZero:u,bRs2:c||m,bImm:S,load:_,store:v,mem:y,regWrite:x,resAlu:x&&(c||l||u||d),resLoad:x&&f,resPc4:x&&(h||g),branch:m,jal:h,jalr:g,pcPlus4:!r&&t.pcSrc===o.PLUS4,pcTarget:ee,pcJalr:!r&&t.pcSrc===o.JALR,ram:y&&b.ram,gpio:y&&b.gpio,uart:y&&b.uart,timer:y&&b.timer,reads:{ram:_&&b.ram,gpio:_&&b.gpio,uart:_&&b.uart,timer:_&&b.timer}}}function cn(e){let t=sn(e);if(e.mode===`idle`||e.busRecent===0)return t;let n=e.busRecent,r=e=>!!(n&(e|e<<4));return{...t,ram:t.ram||r(1),gpio:t.gpio||r(2),uart:t.uart||r(4),timer:t.timer||r(8),load:t.load||!!(n&15),store:t.store||!!(n&240),mem:!0,reads:{ram:t.reads.ram||!!(n&1),gpio:t.reads.gpio||!!(n&2),uart:t.reads.uart||!!(n&4),timer:t.reads.timer||!!(n&8)}}}var ln=class{views;holders;active=`core`;selected={core:null,soc:null};last=null;dim=!0;onSwitch=()=>{};details;constructor(e,t){this.details=t,this.views={core:new it(dt,e=>this.pick(`core`,e)),soc:new it(z,e=>this.pick(`soc`,e))},this.holders={core:document.createElement(`div`),soc:document.createElement(`div`)};for(let t of[`core`,`soc`])this.holders[t].className=`diagram`,this.holders[t].appendChild(this.views[t].svg),e.appendChild(this.holders[t]);let n=Math.max(0,(dt.width-z.width)/2);this.views.soc.svg.setAttribute(`viewBox`,`${-n} 0 ${z.width+2*n} ${z.height}`),this.details.addEventListener(`click`,e=>{e.target.closest(`.close`)&&this.closeDetails()}),this.show(`core`)}closeDetails(){this.selected[this.active]=null,this.views[this.active].select(null),this.drawDetails()}pick(e,t){e===`soc`&&t===`core`?(this.views.soc.select(null),this.show(`core`),this.onSwitch(`core`)):(this.selected[e]=t,this.drawDetails())}show(e){this.active=e,this.holders.core.hidden=e!==`core`,this.holders.soc.hidden=e!==`soc`,this.last?this.update(this.last):this.drawDetails()}update(e){this.last=e,this.views[this.active].update(e,this.active===`soc`?cn(e):sn(e),this.dim),this.drawDetails()}drawDetails(){let e=this.selected[this.active],t=this.last,n=e&&t?this.active===`core`?en(e,t):an(e,t):null;if(this.details.hidden=!n,!n)return;let r=n.rows.map(([e,t])=>`<tr><td>${e}</td><td>${t}</td></tr>`).join(``);this.details.innerHTML=`<div class="dhead"><h2>${n.title}</h2><button class="close" title="Close">×</button></div><table>${r}</table>`}},B=e=>`<code>${e}</code>`,un=[{id:`start`,title:`Quick start`,html:`
<ol>
<li>Pick a program in the <b>Program</b> panel (bottom left), e.g. <i>Fibonacci over UART (program5)</i>. Loading a program is a power-up: all state is cleared.</li>
<li>Press <b>Step</b> to execute one clock. In this single-cycle core one clock = one instruction.</li>
<li>Watch the <b>Core</b> diagram: the blue path is what the current instruction uses; values are written on the wires.</li>
<li>Press <b>Run</b> to keep going at the <b>Speed</b> you set, or <b>Fast-forward</b> to run as fast as possible.</li>
<li>Output appears in the <b>UART terminal</b> and on the <b>LEDs</b>, <b>7-segment</b> and <b>TFT</b> in the Board panel.</li>
</ol>
<p>Press <kbd>Esc</kbd> to close this panel. Use the search box to jump to a block, signal or panel.</p>`},{id:`controls`,title:`Run controls and status`,html:`
<p>The controls sit directly under the diagram.</p>
<table>
<tr><td><b>Reset</b></td><td>Holds ${B(`rst_n`)} low for 3 clocks, like the reset button on the board, then releases it. The rst_synchronizer keeps ${B(`rst`)} high for 2 more clocks. Registers and peripherals reset; <b>data memory is kept</b> (it has no reset).</td></tr>
<tr><td><b>Step</b></td><td>One clock (= one instruction). Disabled while running.</td></tr>
<tr><td><b>Run / Pause</b></td><td>Runs at the speed of the slider; the same button pauses.</td></tr>
<tr><td><b>Fast-forward</b></td><td>Runs as fast as the simulator can (about 0.3 million clocks per second), redrawing about 10 times a second.</td></tr>
<tr><td><b>Speed</b></td><td>1, 10, 100, 1k, 10k, 100k clocks per second, or <b>max</b>. Can be changed while running.</td></tr>
<tr><td><b>Stop on: UART byte</b></td><td>Run / Fast-forward stops when the UART terminal has received a complete byte. The reason is shown at the right, e.g. ${B(`Stopped: UART byte 0x46 'F'`)}.</td></tr>
<tr><td><b>Stop on: GPIO change</b></td><td>Stops when the GPIO OUT or DIR register changes.</td></tr>
<tr><td><b>Breakpoints</b></td><td>Click a line in the <b>Listing</b>. Execution stops <i>before</i> that instruction. Run from a breakpoint continues past it. The count is shown next to the stop options.</td></tr>
</table>
<p><b>Header chips:</b> <b>cycle</b> = clocks since power-up; <b>time</b> = cycles at the board clock of 12 MHz; <b>speed</b> = measured clocks per second; the last chip shows paused, running, fast-forward or reset.</p>
<p>The simulator is about 40 times slower than the real 12 MHz board, so long delays (e.g. 250 ms in program5) take seconds: use Fast-forward.</p>`},{id:`diagrams`,title:`Reading the diagrams`,html:`
<p>Two views, switched with <b>Core</b> / <b>SoC</b> above the diagram.</p>
<table>
<tr><td><b>Blue wires</b></td><td>Data the current instruction uses, with dashes flowing from source to destination.</td></tr>
<tr><td><b>Red wires</b></td><td>Control signals (${B(`reg_write`)}, ${B(`alu_op`)}, ${B(`pc_src`)}, ...). Short red arrows are outputs of the control unit, labelled with name and value.</td></tr>
<tr><td><b>Green wires / borders</b></td><td>SoC view only: pins a peripheral drives on its own (LEDs held, UART sending, 7-segment, TFT), not the current instruction.</td></tr>
<tr><td><b>Grey / faded</b></td><td>Not used this cycle. Untick <b>Dim unused parts</b> to see everything at full strength.</td></tr>
<tr><td><b>Labels on wires</b></td><td>Current values, e.g. ${B(`addr 0x80000000`)}, ${B(`byte_en 1111`)}, ${B(`rdata ...`)}.</td></tr>
<tr><td><b>Hover a wire</b></td><td>Shows its RTL signal name and value.</td></tr>
<tr><td><b>Click a block</b></td><td>Opens a details box (bottom right) with its inputs, outputs and state. Close it with its <b>x</b>.</td></tr>
<tr><td><b>Text in blocks</b></td><td>Live values: PC, the instruction and its disassembly, ALU operation, instruction class, which slave is accessed.</td></tr>
</table>
<p>A block is lit only through lit wires, so a lit block always has a lit input or output. Values shown are those of the <b>current</b> cycle, before the next rising edge.</p>
<p><b>SoC view while running:</b> the bus paths of every access since the last screen update stay lit (e.g. a store to the GPIO between thousands of timer polls). Paused or stepping, only the current instruction is shown. Click ${B(`rv32i_core`)} to open the Core view.</p>`},{id:`core`,title:`Core and datapath`,html:`
<p>Single-cycle RV32I (${B(`rtl/core/rv32i_core.sv`)}): every instruction completes in one clock.</p>
<table>
<tr><td><b>PC, PC mux</b></td><td>${B(`PC`)} holds ${B(`pc_current`)}. The PC mux picks the next PC: ${B(`00`)} PC + 4, ${B(`01`)} PC + imm (taken branch, JAL), ${B(`10`)} JALR target. Its select is ${B(`pc_src`)} from ${B(`branch_logic`)}.</td></tr>
<tr><td><b>Instruction memory</b></td><td>1K x 32, synchronous read. Fetch happens on the rising edge with the <i>next</i> PC as address (${B(`instruction_addr`)} = pc_mux_out, 0 in reset), so the instruction for the new PC is ready when the PC changes.</td></tr>
<tr><td><b>Control unit</b></td><td>${B(`controller`)} decodes the opcode into the control signals; ${B(`alu_decoder`)} turns alu_kind, funct3 and funct7[5] into ${B(`alu_op`)}; ${B(`branch_logic`)} uses ${B(`zero`)}, funct3 and branch/jal/jalr to choose ${B(`pc_src`)}.</td></tr>
<tr><td><b>Register file</b></td><td>32 x 32. Reads ${B(`rs1`)} / ${B(`rs2`)} asynchronously (${B(`rdata1`)}, ${B(`rdata2`)}); writes ${B(`rd`)} with ${B(`result`)} on the rising edge when ${B(`reg_write`)} is 1. x0 always reads 0.</td></tr>
<tr><td><b>Imm generator</b></td><td>Builds the I, S, B, J or U immediate (${B(`imm_src`)}), sign-extended to 32 bits.</td></tr>
<tr><td><b>A mux</b></td><td>${B(`00`)} constant 0 (LUI), ${B(`01`)} rdata1, ${B(`10`)} PC (AUIPC); select ${B(`a_sel`)}.</td></tr>
<tr><td><b>B mux</b></td><td>${B(`0`)} rdata2, ${B(`1`)} imm; select ${B(`alu_src`)}.</td></tr>
<tr><td><b>ALU</b></td><td>ADD SUB AND OR XOR SLT SLTU SLL SRL SRA. ${B(`zero`)} goes to branch_logic (branches compare with SUB, SLT or SLTU).</td></tr>
<tr><td><b>store_unit</b></td><td>Moves rdata2 into the right byte lanes (${B(`wdata`)}) and sets ${B(`byte_en`)} from funct3 (SB/SH/SW) and address bits [1:0].</td></tr>
<tr><td><b>load_unit</b></td><td>Picks the byte or halfword from ${B(`rdata`)} using address bits [1:0] and sign- or zero-extends it (LB, LH, LW, LBU, LHU).</td></tr>
<tr><td><b>jalr_mask</b></td><td>ALU result with bit 0 cleared: the JALR target.</td></tr>
<tr><td><b>Result mux</b></td><td>${B(`00`)} ALU, ${B(`01`)} load data, ${B(`10`)} PC + 4 (JAL, JALR); select ${B(`result_src`)}.</td></tr>
</table>
<p><b>Path per instruction</b> (what lights up):</p>
<table>
<tr><td>R-type / I-type</td><td>rs1 (+ rs2 or imm) -> ALU -> result mux 00 -> rd</td></tr>
<tr><td>Load</td><td>rs1 + imm -> ALU = address -> data bus (re) -> load_unit -> result mux 01 -> rd</td></tr>
<tr><td>Store</td><td>rs1 + imm -> address; rdata2 -> store_unit -> wdata + byte_en -> data bus</td></tr>
<tr><td>Branch</td><td>ALU compares rs1, rs2 -> zero -> branch_logic -> PC + imm if taken, else PC + 4</td></tr>
<tr><td>JAL</td><td>PC + imm -> PC; PC + 4 -> rd</td></tr>
<tr><td>JALR</td><td>(rs1 + imm) &amp; ~1 -> PC; PC + 4 -> rd</td></tr>
<tr><td>LUI / AUIPC</td><td>0 + imm / PC + imm -> rd</td></tr>
</table>
<p>FENCE, ECALL and EBREAK execute as <b>no-ops</b> (no traps in this core). An instruction that writes x0 (e.g. ${B(`nop`)}) uses no datapath beyond fetch and PC + 4. While ${B(`rst`)} is 1, all writes are gated off.</p>`},{id:`bus`,title:`SoC bus and memory map`,html:`
<p>Harvard design: instructions come from the instruction memory only; loads and stores go over the data bus (${B(`rtl/bus`)}).</p>
<table>
<tr><td><b>Address</b></td><td><b>Slave</b></td><td><b>Decode</b></td></tr>
<tr><td>${B(`0x0000_0000`)}</td><td>data_memory (RAM), 256 words = 1 KB</td><td>addr[31] = 0</td></tr>
<tr><td>${B(`0x8000_0000`)}</td><td>gpio</td><td>addr[31] = 1, addr[9:8] = 00</td></tr>
<tr><td>${B(`0x8000_0100`)}</td><td>uart</td><td>addr[9:8] = 01</td></tr>
<tr><td>${B(`0x8000_0200`)}</td><td>timer</td><td>addr[9:8] = 10</td></tr>
<tr><td>${B(`0x8000_0300`)}</td><td>none</td><td>addr[9:8] = 11: reads 0, writes ignored</td></tr>
</table>
<p>RAM only decodes address bits [9:2], so it repeats every 1 KB. Peripheral registers are selected by address bits [4:2].</p>
<table>
<tr><td><b>bus_decoder</b></td><td>One-hot select from addr[31] and addr[9:8]. Its block shows which slave is accessed.</td></tr>
<tr><td><b>bus_gate x 4</b></td><td>Passes ${B(`byte_en`)} (which bytes a store writes) and ${B(`re`)} (read strobe, 1 during loads) only to the selected slave.</td></tr>
<tr><td><b>bus_read_mux</b></td><td>Returns the selected slave's read data as ${B(`dmem_rdata`)} (0 when nothing is selected).</td></tr>
</table>
<p>Labels on the SoC bus: ${B(`addr`)} = address from the core, ${B(`byte_en`)} (4 bits, one per byte lane) with ${B(`re`)}, ${B(`rdata`)} = data returned to the core. All accesses complete in the same cycle (no wait states).</p>`},{id:`periph`,title:`Peripheral registers`,html:`
<p><b>GPIO</b> (${B(`0x8000_0000`)}), 32 bits:</p>
<table>
<tr><td>0x00 OUT</td><td>R/W</td><td>Level driven on pins whose DIR bit is 1</td></tr>
<tr><td>0x04 IN</td><td>R</td><td>Pin levels after a 2-flip-flop synchroniser (2 clocks late)</td></tr>
<tr><td>0x08 DIR</td><td>R/W</td><td>1 = output, 0 = input (reset 0)</td></tr>
</table>
<p><b>UART</b> (${B(`0x8000_0100`)}), 8N1:</p>
<table>
<tr><td>0x00 DATA</td><td>W / R</td><td>Write byte 0: send it (ignored while TX_BUSY). Read: last received byte, clears RX_VALID</td></tr>
<tr><td>0x04 STATUS</td><td>R / W1C</td><td>bit 0 TX_BUSY, bit 1 RX_VALID, bit 2 RX_OVERRUN (write 1 to clear)</td></tr>
<tr><td>0x08 BAUD</td><td>R/W</td><td>0 9600, 1 19200, 2 38400, 3 57600, 4 115200 (reset), 5 230400</td></tr>
</table>
<p><b>Timer</b> (${B(`0x8000_0200`)}):</p>
<table>
<tr><td>0x00 CTRL</td><td>R/W</td><td>bit 0 EN</td></tr>
<tr><td>0x04 COUNT</td><td>R/W</td><td>Counter (a write wins over the tick)</td></tr>
<tr><td>0x08 CMP</td><td>R/W</td><td>Compare value</td></tr>
<tr><td>0x0C STATUS</td><td>R / W1C</td><td>bit 0 MATCH: set when EN and COUNT = CMP</td></tr>
<tr><td>0x10 PRESCALE</td><td>R/W</td><td>COUNT increments every PRESCALE + 1 clocks (11999 = 1 kHz at 12 MHz)</td></tr>
</table>
<p>No peripheral raises interrupts: programs poll the status bits. The current values are in the Board panel under <b>Peripheral registers</b>, and in the details box when you click the block in the SoC view.</p>`},{id:`board`,title:`Board, pins and devices`,html:`
<table>
<tr><td><b>LEDs</b> gpio[5:0]</td><td>Active low: a pin driven to 0 lights its LED. Set the DIR bits first.</td></tr>
<tr><td><b>Button</b> gpio[6]</td><td>Hold the <b>Button</b> to press it. Pressed = 0, released = 1 (pull-up). Keep DIR bit 6 = 0 and read IN bit 6.</td></tr>
<tr><td><b>7-segment</b> gpio[19:8]</td><td>4 digits, common cathode. gpio[15:8] = segments a b c d e f g dp (active high); gpio[19:16] = digit selects DIG0..DIG3 (active high, DIG0 leftmost). Multiplex the digits from the program; the display shows each segment with the brightness of its lit time.</td></tr>
<tr><td><b>ST7735 TFT</b> gpio[29:24]</td><td>128 x 160, RGB565, SPI mode 0 driven by the program. gpio[24] SCK, [25] MOSI, [26] CS (low = selected), [27] DC (0 = command), [28] RST (low = reset), [29] backlight. Commands modelled: SWRESET, SLPIN/SLPOUT, INVON/INVOFF, DISPON/DISPOFF, CASET, RASET, RAMWR, MADCTL, COLMOD.</td></tr>
<tr><td><b>Attached to the GPIO</b></td><td>Ticks for the 7-segment and TFT: this is the external wiring of your board. Unticked, the device is not connected and its pins are plain GPIO.</td></tr>
<tr><td><b>UART terminal</b></td><td>Shows what the program sends on ${B(`uart_tx`)} (pin 17), at the baud rate set in BAUD. Type in the box and press Enter to send bytes to ${B(`uart_rx`)} (pin 18). Unprintable bytes show as ${B(`&lt;xx&gt;`)}.</td></tr>
<tr><td><b>Clock and reset</b></td><td>sys_clk 27 MHz -> rPLL -> 12 MHz. rst_n (button S1) and the PLL lock go through the rst_synchronizer.</td></tr>
</table>
<p>Undriven GPIO pins read 1. Each byte of the GPIO can be written alone with ${B(`sb`)}: byte 1 = segments, byte 2 = digit selects, byte 3 = TFT lines.</p>`},{id:`program`,title:`Program panel and assembler`,html:`
<table>
<tr><td><b>Program list</b></td><td>The test programs (program1-5), the examples (7-segment counter, TFT colour bars) and <b>my program</b> (your own code).</td></tr>
<tr><td><b>Code</b></td><td>Assembly editor. <b>Assemble and load</b> (or <kbd>Ctrl</kbd>+<kbd>Enter</kbd>) assembles and loads it; errors are listed with line numbers and nothing is loaded. Editing a built-in program switches the list to <i>my program</i>.</td></tr>
<tr><td><b>Listing</b></td><td>Address, your source line and the disassembly of each word. The current PC is highlighted; click a line for a breakpoint (red mark).</td></tr>
</table>
<p><b>Assembler</b> (GNU syntax): all RV32I instructions; registers ${B(`x0`)}-${B(`x31`)} or ABI names (${B(`zero ra sp gp tp t0-t6 s0-s11 fp a0-a7`)}); labels; ${B(`.equ`)} / ${B(`.set`)}; ${B(`.word`)}; numbers like ${B(`42 -5 0x1F 0b101 'A' '\\n'`)}; ${B(`%hi()`)} / ${B(`%lo()`)}; comments with ${B(`#`)} or ${B(`//`)}.</p>
<p>Pseudo-instructions: ${B(`nop li la mv not neg seqz snez sltz sgtz beqz bnez blez bgez bltz bgtz bgt ble bgtu bleu j jal label jr jalr rs ret call tail`)}. ${B(`li`)} becomes one ${B(`addi`)} for 12-bit values, else ${B(`lui`)} + ${B(`addi`)}.</p>
<p>Code goes to instruction memory from address 0 (max 1024 words). ${B(`.data`)} is not supported: data memory cannot be preloaded, so build tables with stores at run time. The CPU never stops by itself: end a program with ${B(`end: j end`)}.</p>`},{id:`regs`,title:`Register file and data memory panels`,html:`
<table>
<tr><td><b>Register file</b></td><td>x0-x31 with ABI names and hex values. <b>Yellow</b>: changed since the last screen update. <b>Blue outline</b>: the register the current instruction writes. Hover a register for its signed and unsigned value.</td></tr>
<tr><td><b>Data memory</b></td><td>All 256 words: rows of 8, row address on the left, byte offset on top. Zero words are faded, <b>yellow</b> = changed since the last update, <b>blue outline</b> = read or written this cycle. Hover a cell for its address.</td></tr>
</table>`},{id:`debug`,title:`Debugging and common workflows`,html:`
<p><b>Step through a program</b></p>
<ol><li>Load it, click <b>Step</b> and watch the Core diagram: the instruction is in the Instruction memory block, the next PC on the PC mux.</li>
<li>Click a block (ALU, load_unit, Register file) to see every input and output of that cycle.</li></ol>
<p><b>Check a load or store (lw / sw)</b></p>
<ol><li>Set a breakpoint on the line in the Listing, Run, then Step once.</li>
<li>Before the step: the address is on ${B(`alu_res`)} / ${B(`addr`)}, the store data on ${B(`wdata`)} with ${B(`byte_en`)}, or the loaded word on ${B(`rdata`)}.</li>
<li>Switch to the SoC view to see which slave the address selects (bus_decoder).</li>
<li>After the step: check the Data memory panel (store) or the destination register (load).</li></ol>
<p><b>Follow a branch or loop</b>: look at ${B(`zero`)}, ${B(`branch_logic`)} (taken / not taken) and ${B(`pc_src`)}. Put a breakpoint inside the loop and Run to stop once per pass.</p>
<p><b>Wait for output</b>: tick <b>Stop on: UART byte</b> and Fast-forward to stop at each character; tick <b>GPIO change</b> to stop when the LEDs or other pins change.</p>
<p><b>Unexpected values</b></p>
<ul>
<li>A store to ${B(`0x8000_0000`)} is not data memory: it writes GPIO OUT. RAM is at ${B(`0x0000_0000`)}.</li>
<li>Reads from ${B(`0x8000_0300`)} return 0 (unmapped).</li>
<li>LEDs stay off: DIR bits not set, or OUT bit is 1 (active low).</li>
<li>Button never reads 0: DIR bit 6 is 1 (the GPIO drives the pin).</li>
<li>UART prints nothing: the program must wait for TX_BUSY = 0 before each DATA write.</li>
<li>Timer never matches: CTRL.EN = 0, or COUNT passed CMP before you cleared MATCH.</li>
<li>Program runs on after its end: add ${B(`end: j end`)}; otherwise the fetch wraps to word 0 after 1024 words.</li>
</ul>`}],dn=Object.assign({"../../program/program1.hex":`00500093  // addi x1, x0, 5
00700113  // addi x2, x0, 7
002081B3  // add  x3, x1, x2
FFF00213  // addi x4, x0, -1
004182B3  // add  x5, x3, x4
00100013  // addi x0, x0, 1
00000333  // add  x6, x0, x0`,"../../program/program2.hex":`00700093  // addi  x1, x0, 7\r
FFD00113  // addi  x2, x0, -3\r
402081B3  // sub   x3, x1, x2\r
0020F233  // and   x4, x1, x2\r
0020E2B3  // or    x5, x1, x2\r
0020C333  // xor   x6, x1, x2\r
001123B3  // slt   x7, x2, x1\r
00113433  // sltu  x8, x2, x1\r
001094B3  // sll   x9, x1, x1\r
00115533  // srl   x10, x2, x1\r
401155B3  // sra   x11, x2, x1\r
0030F613  // andi  x12, x1, 3\r
0080E693  // ori   x13, x1, 8\r
FFF0C713  // xori  x14, x1, -1\r
00012793  // slti  x15, x2, 0\r
0080B813  // sltiu x16, x1, 8\r
00409893  // slli  x17, x1, 4\r
01C15913  // srli  x18, x2, 28\r
40115993  // srai  x19, x2, 1\r
FFF00A13  // addi  x20, x0, -1\r
04000A93  // addi  x21, x0, 64\r
002AA023  // sw    x2, 0(x21)\r
000AAB03  // lw    x22, 0(x21)\r
001A8223  // sb    x1, 4(x21)\r
004A8B83  // lb    x23, 4(x21)\r
002A9423  // sh    x2, 8(x21)\r
008A9C03  // lh    x24, 8(x21)\r
008ADC83  // lhu   x25, 8(x21)\r
000A8D03  // lb    x26, 0(x21)\r
000ACD83  // lbu   x27, 0(x21)\r
001A81A3  // sb    x1, 3(x21)\r
000AAE03  // lw    x28, 0(x21)`,"../../program/program3.hex":`00000513  // 000: addi  x10, x0, 0      # count of wrongly executed instructions\r
00000593  // 004: addi  x11, x0, 0      # count of not-taken fall-throughs\r
00500093  // 008: addi  x1, x0, 5\r
00000113  // 00C: addi  x2, x0, 0\r
00110133  // 010: add   x2, x2, x1      # loop: sum += x1\r
FFF08093  // 014: addi  x1, x1, -1\r
FE009CE3  // 018: bne   x1, x0, loop    # taken 4 times\r
FFF00193  // 01C: addi  x3, x0, -1\r
00100213  // 020: addi  x4, x0, 1\r
00008463  // 024: beq   x1, x0, +8      # taken\r
00150513  // 028: addi  x10, x10, 1     # must be skipped\r
0041C463  // 02C: blt   x3, x4, +8      # taken\r
00150513  // 030: addi  x10, x10, 1     # must be skipped\r
00326463  // 034: bltu  x4, x3, +8      # taken\r
00150513  // 038: addi  x10, x10, 1     # must be skipped\r
00325463  // 03C: bge   x4, x3, +8      # taken\r
00150513  // 040: addi  x10, x10, 1     # must be skipped\r
0041F463  // 044: bgeu  x3, x4, +8      # taken\r
00150513  // 048: addi  x10, x10, 1     # must be skipped\r
00419463  // 04C: bne   x3, x4, +8      # taken\r
00150513  // 050: addi  x10, x10, 1     # must be skipped\r
00418463  // 054: beq   x3, x4, +8      # not taken\r
00158593  // 058: addi  x11, x11, 1     # must run\r
00009463  // 05C: bne   x1, x0, +8      # not taken\r
00158593  // 060: addi  x11, x11, 1     # must run\r
00324463  // 064: blt   x4, x3, +8      # not taken\r
00158593  // 068: addi  x11, x11, 1     # must run\r
0041D463  // 06C: bge   x3, x4, +8      # not taken\r
00158593  // 070: addi  x11, x11, 1     # must run\r
0041E463  // 074: bltu  x3, x4, +8      # not taken\r
00158593  // 078: addi  x11, x11, 1     # must run\r
00327463  // 07C: bgeu  x4, x3, +8      # not taken\r
00158593  // 080: addi  x11, x11, 1     # must run\r
00C002EF  // 084: jal   x5, func        # call\r
02A00393  // 088: addi  x7, x0, 42      # runs after return\r
00C0006F  // 08C: jal   x0, after       # jump over func\r
07B00313  // 090: addi  x6, x0, 123     # func\r
00028067  // 094: jalr  x0, 0(x5)       # return\r
12345437  // 098: lui   x8, 0x12345\r
00001497  // 09C: auipc x9, 1\r
0AD00693  // 0A0: addi  x13, x0, 0xAD   # odd address\r
00068667  // 0A4: jalr  x12, 0(x13)     # target 0xAD & ~1 = 0xAC\r
00150513  // 0A8: addi  x10, x10, 1     # must be skipped\r
00700713  // 0AC: addi  x14, x0, 7      # JALR lands here\r
0000006F  // 0B0: jal   x0, end         # stop: jump to itself`,"../../program/program4.hex":`800002B7  // 000: _start: lui x5, 0x80000\r
10028313  // 004: addi x6, x5, 0x100\r
20028393  // 008: addi x7, x5, 0x200\r
0FF00413  // 00C: addi x8, x0, 0xff\r
0082A423  // 010: sw x8, 0x8(x5)\r
0A500413  // 014: addi x8, x0, 0xa5\r
0082A023  // 018: sw x8, 0x0(x5)\r
0003A823  // 01C: sw x0, 0x10(x7)\r
00500413  // 020: addi x8, x0, 0x5\r
0083A423  // 024: sw x8, 0x8(x7)\r
00100413  // 028: addi x8, x0, 0x1\r
0083A023  // 02C: sw x8, 0x0(x7)\r
00A00493  // 030: addi x9, x0, 0xa\r
FFF48493  // 034: delay: addi x9, x9, -0x1\r
FE049EE3  // 038: bne x9, x0, 0x34 <delay>\r
0043A583  // 03C: lw x11, 0x4(x7)\r
00C3A603  // 040: lw x12, 0xc(x7)\r
0083A623  // 044: sw x8, 0xc(x7)\r
00C3A683  // 048: lw x13, 0xc(x7)\r
0042A503  // 04C: lw x10, 0x4(x5)\r
04F00413  // 050: addi x8, x0, 0x4f\r
00832023  // 054: sw x8, 0x0(x6)\r
00432483  // 058: wait_tx1: lw x9, 0x4(x6)\r
0014F493  // 05C: andi x9, x9, 0x1\r
FE049CE3  // 060: bne x9, x0, 0x58 <wait_tx1>\r
04B00413  // 064: addi x8, x0, 0x4b\r
00832023  // 068: sw x8, 0x0(x6)\r
00432483  // 06C: wait_tx2: lw x9, 0x4(x6)\r
0014F493  // 070: andi x9, x9, 0x1\r
FE049CE3  // 074: bne x9, x0, 0x6c <wait_tx2>\r
00432483  // 078: wait_rx: lw x9, 0x4(x6)\r
0024F493  // 07C: andi x9, x9, 0x2\r
FE048CE3  // 080: beq x9, x0, 0x78 <wait_rx>\r
00032703  // 084: lw x14, 0x0(x6)\r
00432783  // 088: lw x15, 0x4(x6)\r
3002A803  // 08C: lw x16, 0x300(x5)\r
0000006F  // 090: end: jal x0, 0x90 <end>\r
`,"../../program/program5.hex":`800002B7  // 000: _start: lui x5, 0x80000\r
10028313  // 004: addi x6, x5, 0x100\r
20028393  // 008: addi x7, x5, 0x200\r
00100413  // 00C: li x8, 0x1\r
0082A423  // 010: sw x8, 0x8(x5)\r
00000A93  // 014: li x21, 0x0\r
0152A023  // 018: sw x21, 0x0(x5)\r
00003437  // 01C: lui x8, 0x3\r
EDF40413  // 020: addi x8, x8, -0x121\r
0083A823  // 024: sw x8, 0x10(x7)\r
0FA00413  // 028: li x8, 0xfa\r
0083A423  // 02C: sw x8, 0x8(x7)\r
00100413  // 030: li x8, 0x1\r
0083A023  // 034: sw x8, 0x0(x7)\r
00100413  // 038: li x8, 0x1\r
02400493  // 03C: li x9, 0x24\r
0084A023  // 040: pow_loop: sw x8, 0x0(x9)\r
00341513  // 044: slli x10, x8, 0x3\r
00141593  // 048: slli x11, x8, 0x1\r
00B50433  // 04C: add x8, x10, x11\r
FFC48493  // 050: addi x9, x9, -0x4\r
FE04D6E3  // 054: bgez x9, 0x40\r
00000913  // 058: restart: li x18, 0x0\r
00000993  // 05C: li x19, 0x0\r
00100A13  // 060: li x20, 0x1\r
04600713  // 064: line: li x14, 0x46\r
10800FEF  // 068: jal x31, 0x170\r
02800713  // 06C: li x14, 0x28\r
10000FEF  // 070: jal x31, 0x170\r
00090513  // 074: mv x10, x18\r
0A4000EF  // 078: jal 0x11c\r
02900713  // 07C: li x14, 0x29\r
0F000FEF  // 080: jal x31, 0x170\r
02000713  // 084: li x14, 0x20\r
0E800FEF  // 088: jal x31, 0x170\r
03D00713  // 08C: li x14, 0x3d\r
0E000FEF  // 090: jal x31, 0x170\r
02000713  // 094: li x14, 0x20\r
0D800FEF  // 098: jal x31, 0x170\r
00098513  // 09C: mv x10, x19\r
07C000EF  // 0A0: jal 0x11c\r
00D00713  // 0A4: li x14, 0xd\r
0C800FEF  // 0A8: jal x31, 0x170\r
00A00713  // 0AC: li x14, 0xa\r
0C000FEF  // 0B0: jal x31, 0x170\r
001ACA93  // 0B4: xori x21, x21, 0x1\r
0152A023  // 0B8: sw x21, 0x0(x5)\r
044000EF  // 0BC: jal 0x100\r
02F00413  // 0C0: li x8, 0x2f\r
00890C63  // 0C4: beq x18, x8, 0xdc\r
01498433  // 0C8: add x8, x19, x20\r
000A0993  // 0CC: mv x19, x20\r
00040A13  // 0D0: mv x20, x8\r
00190913  // 0D4: addi x18, x18, 0x1\r
F8DFF06F  // 0D8: j 0x64\r
00D00713  // 0DC: done: li x14, 0xd\r
09000FEF  // 0E0: jal x31, 0x170\r
00A00713  // 0E4: li x14, 0xa\r
08800FEF  // 0E8: jal x31, 0x170\r
00800B13  // 0EC: li x22, 0x8\r
010000EF  // 0F0: pause: jal 0x100\r
FFFB0B13  // 0F4: addi x22, x22, -0x1\r
FE0B1CE3  // 0F8: bnez x22, 0xf0\r
F5DFF06F  // 0FC: j 0x58\r
0003A223  // 100: wait: sw x0, 0x4(x7)\r
00100413  // 104: li x8, 0x1\r
0083A623  // 108: sw x8, 0xc(x7)\r
00C3A403  // 10C: wait_loop: lw x8, 0xc(x7)\r
00147413  // 110: andi x8, x8, 0x1\r
FE040CE3  // 114: beqz x8, 0x10c\r
00008067  // 118: ret\r
00000593  // 11C: print_dec: li x11, 0x0\r
00000613  // 120: li x12, 0x0\r
00A00693  // 124: li x13, 0xa\r
0005A783  // 128: digit: lw x15, 0x0(x11)\r
03000713  // 12C: li x14, 0x30\r
00F56863  // 130: sub_loop: bltu x10, x15, 0x140\r
40F50533  // 134: sub x10, x10, x15\r
00170713  // 138: addi x14, x14, 0x1\r
FF5FF06F  // 13C: j 0x130\r
03000793  // 140: sub_done: li x15, 0x30\r
00F71A63  // 144: bne x14, x15, 0x158\r
00061863  // 148: bnez x12, 0x158\r
00100793  // 14C: li x15, 0x1\r
00F68463  // 150: beq x13, x15, 0x158\r
00C0006F  // 154: j 0x160\r
00100613  // 158: emit: li x12, 0x1\r
01400FEF  // 15C: jal x31, 0x170\r
00458593  // 160: next: addi x11, x11, 0x4\r
FFF68693  // 164: addi x13, x13, -0x1\r
FC0690E3  // 168: bnez x13, 0x128\r
00008067  // 16C: ret\r
00432783  // 170: putc: lw x15, 0x4(x6)\r
0017F793  // 174: andi x15, x15, 0x1\r
FE079CE3  // 178: bnez x15, 0x170\r
00E32023  // 17C: sw x14, 0x0(x6)\r
000F8067  // 180: jr x31\r
`,"../../program/program6.hex":`// Simple Branch Code\r
00100093   // 0x00: addi x1, x0, 1         ; branch compare operand A = 1\r
00100113   // 0x04: addi x2, x0, 1         ; branch compare operand B = 1\r
00208663   // 0x08: beq  x1, x2, +12     ; taken -> target is 0x14 (0x08 + 0x0C)\r
00100513   // 0x0C: addi x10, x0, 1        ; SHADOW #1 (must stay 0 if flushed; =1 if no flush)\r
00100593   // 0x10: addi x11, x0, 1        ; SHADOW #2 (often leaks in 2-stage/redirect lag)\r
00100193   // 0x14: addi x3, x0, 1         ; TARGET: proves branch landed at 0x14\r
0000006f   // 0x18: jal  x0, 0           ; halt loop (spin at 0x18)`}),er=Object.assign({"../../program/program4.S":`# program4: I/O test through the SoC bus (GPIO, timer, UART, unmapped hole)\r
    .text\r
    .globl _start\r
_start:\r
    lui   x5, 0x80000           # x5 = 0x8000_0000  GPIO base\r
    addi  x6, x5, 0x100         # x6 = 0x8000_0100  UART base\r
    addi  x7, x5, 0x200         # x7 = 0x8000_0200  timer base\r
\r
    # ---------- GPIO: pins 7:0 outputs = 0xA5 ----------\r
    li    x8, 0xFF\r
    sw    x8, 8(x5)             # DIR = 0x0000_00FF\r
    li    x8, 0xA5\r
    sw    x8, 0(x5)             # OUT = 0x0000_00A5\r
\r
    # ---------- timer: count every clock, compare 5 ----------\r
    sw    x0, 16(x7)            # PRESCALE = 0\r
    li    x8, 5\r
    sw    x8, 8(x7)             # CMP = 5\r
    li    x8, 1\r
    sw    x8, 0(x7)             # CTRL.EN = 1\r
    li    x9, 10\r
delay:\r
    addi  x9, x9, -1\r
    bnez  x9, delay\r
    lw    x11, 4(x7)            # COUNT (> 5)\r
    lw    x12, 12(x7)           # STATUS: MATCH = 1\r
    sw    x8, 12(x7)            # write 1: clear MATCH\r
    lw    x13, 12(x7)           # STATUS: 0\r
\r
    # ---------- GPIO IN: outputs + external levels ----------\r
    lw    x10, 4(x5)            # IN\r
\r
    # ---------- UART TX "OK" ----------\r
    li    x8, 0x4F              # 'O'\r
    sw    x8, 0(x6)\r
wait_tx1:\r
    lw    x9, 4(x6)\r
    andi  x9, x9, 1             # TX_BUSY\r
    bnez  x9, wait_tx1\r
    li    x8, 0x4B              # 'K'\r
    sw    x8, 0(x6)\r
wait_tx2:\r
    lw    x9, 4(x6)\r
    andi  x9, x9, 1\r
    bnez  x9, wait_tx2\r
\r
    # ---------- UART RX: wait for a byte ----------\r
wait_rx:\r
    lw    x9, 4(x6)\r
    andi  x9, x9, 2             # RX_VALID\r
    beqz  x9, wait_rx\r
    lw    x14, 0(x6)            # received byte\r
    lw    x15, 4(x6)            # STATUS after the read: 0\r
\r
    # ---------- unmapped I/O block reads 0 ----------\r
    lw    x16, 0x300(x5)\r
\r
end:\r
    j     end\r
`,"../../program/program5.S":`# program5: Fibonacci over UART (board demo)\r
#\r
# Prints F(0) .. F(47) in decimal at 115200 baud (8N1), one line every\r
# 250 ms, then waits 2 s and starts again, forever. F(47) = 2971215073 is\r
# the largest Fibonacci number that fits in 32 bits (unsigned).\r
# LED0 (gpio[0], active low) toggles on every line as a heartbeat.\r
#\r
# Output:  F(0) = 0\r
#          F(1) = 1\r
#          ...\r
#          F(47) = 2971215073\r
#\r
# RV32I has no divide, so decimal digits come from repeated subtraction\r
# of powers of ten. The instruction memory cannot be read by loads\r
# (Harvard), so the power table is computed at startup and kept in RAM\r
# at 0x000-0x027: word i = 10^(9-i).  p*10 = (p << 3) + (p << 1).\r
#\r
# Registers\r
#   x5  GPIO base   0x8000_0000      x18 n        x19 F(n)    x20 F(n+1)\r
#   x6  UART base   0x8000_0100      x21 LED value\r
#   x7  timer base  0x8000_0200\r
#   x1  return address of print_dec / wait\r
#   x31 return address of putc (so print_dec can call it without a stack)\r
\r
    .text\r
    .globl _start\r
_start:\r
    lui   x5, 0x80000           # GPIO  0x8000_0000\r
    addi  x6, x5, 0x100         # UART  0x8000_0100\r
    addi  x7, x5, 0x200         # timer 0x8000_0200\r
\r
    # ---------- GPIO: LED0 output, on ----------\r
    li    x8, 1\r
    sw    x8, 8(x5)             # DIR = 1: gpio[0] is an output\r
    li    x21, 0\r
    sw    x21, 0(x5)            # OUT = 0: LED0 on (active low)\r
\r
    # ---------- timer: 1 ms ticks, compare 250 ----------\r
    li    x8, 11999\r
    sw    x8, 16(x7)            # PRESCALE = 11999: 12 MHz / 12000 = 1 kHz\r
    li    x8, 250\r
    sw    x8, 8(x7)             # CMP = 250 ms\r
    li    x8, 1\r
    sw    x8, 0(x7)             # CTRL.EN = 1\r
\r
    # ---------- powers of ten in RAM ----------\r
    li    x8, 1                 # p = 10^0\r
    li    x9, 36                # address of word 9\r
pow_loop:\r
    sw    x8, 0(x9)\r
    slli  x10, x8, 3            # p*8\r
    slli  x11, x8, 1            # p*2\r
    add   x8, x10, x11          # p*10\r
    addi  x9, x9, -4\r
    bge   x9, x0, pow_loop      # words 9 .. 0\r
\r
    # ---------- main loop ----------\r
restart:\r
    li    x18, 0                # n = 0\r
    li    x19, 0                # F(0)\r
    li    x20, 1                # F(1)\r
line:\r
    li    x14, 'F'\r
    jal   x31, putc\r
    li    x14, '('\r
    jal   x31, putc\r
    mv    x10, x18\r
    jal   x1, print_dec         # n\r
    li    x14, ')'\r
    jal   x31, putc\r
    li    x14, ' '\r
    jal   x31, putc\r
    li    x14, '='\r
    jal   x31, putc\r
    li    x14, ' '\r
    jal   x31, putc\r
    mv    x10, x19\r
    jal   x1, print_dec         # F(n)\r
    li    x14, '\\r'\r
    jal   x31, putc\r
    li    x14, '\\n'\r
    jal   x31, putc\r
\r
    xori  x21, x21, 1\r
    sw    x21, 0(x5)            # toggle LED0\r
    jal   x1, wait              # 250 ms\r
\r
    li    x8, 47\r
    beq   x18, x8, done         # F(47) printed\r
    add   x8, x19, x20          # F(n+2)\r
    mv    x19, x20\r
    mv    x20, x8\r
    addi  x18, x18, 1\r
    j     line\r
\r
done:\r
    li    x14, '\\r'\r
    jal   x31, putc\r
    li    x14, '\\n'\r
    jal   x31, putc\r
    li    x22, 8                # 8 x 250 ms = 2 s\r
pause:\r
    jal   x1, wait\r
    addi  x22, x22, -1\r
    bnez  x22, pause\r
    j     restart\r
\r
# ---------- wait: one timer period (CMP ms) ----------\r
# clobbers x8\r
wait:\r
    sw    x0, 4(x7)             # COUNT = 0\r
    li    x8, 1\r
    sw    x8, 12(x7)            # clear MATCH (W1C)\r
wait_loop:\r
    lw    x8, 12(x7)\r
    andi  x8, x8, 1             # MATCH\r
    beqz  x8, wait_loop\r
    ret                         # jalr x0, 0(x1)\r
\r
# ---------- print_dec: x10 as unsigned decimal, no leading zeros ----------\r
# clobbers x10-x13, x14, x15\r
print_dec:\r
    li    x11, 0                # table pointer (10^9 first)\r
    li    x12, 0                # 1 once a digit has been printed\r
    li    x13, 10               # digits left\r
digit:\r
    lw    x15, 0(x11)           # p = 10^k\r
    li    x14, '0'\r
sub_loop:\r
    bltu  x10, x15, sub_done    # unsigned: values reach 2^32 - 1\r
    sub   x10, x10, x15\r
    addi  x14, x14, 1           # next digit character\r
    j     sub_loop\r
sub_done:\r
    li    x15, '0'\r
    bne   x14, x15, emit        # digit not 0\r
    bnez  x12, emit             # zero inside the number\r
    li    x15, 1\r
    beq   x13, x15, emit        # last digit: print a single 0\r
    j     next\r
emit:\r
    li    x12, 1\r
    jal   x31, putc\r
next:\r
    addi  x11, x11, 4\r
    addi  x13, x13, -1\r
    bnez  x13, digit\r
    jalr  x0, 0(x1)\r
\r
# ---------- putc: send x14 ----------\r
# waits until the transmitter is idle, then writes DATA; clobbers x15\r
putc:\r
    lw    x15, 4(x6)            # STATUS\r
    andi  x15, x15, 1           # TX_BUSY\r
    bnez  x15, putc\r
    sw    x14, 0(x6)            # DATA: start sending\r
    jalr  x0, 0(x31)\r
`}),V=e=>(e.split(`/`).pop()??``).replace(/\.(hex|S)$/,``),tr=Object.keys(dn).map(V).sort().map(t=>{let n=Object.entries(er).find(([e])=>V(e)===t)?.[1],r=Object.entries(dn).find(([e])=>V(e)===t)?.[1]??``;return{name:t,source:n??`# ${t}: generated from ${t}.hex (no .S source in program/)
    .text
`+ue(e(r),l)}}),nr=Object.assign({"./examples/sevenseg.S":`# sevenseg.S - hex counter on the 4-digit 7-segment display (common cathode)\r
#\r
# Pins (approved pin plan): gpio[15:8] segments a..g, dp (active high),\r
# gpio[19:16] digit selects DIG0..DIG3 (active high, DIG0 = leftmost).\r
# Multiplexing: one digit every 1 ms (timer, prescale 11999 = 1 kHz at 12 MHz);\r
# the counter goes up every 20 ms. Writes use sb so each byte of the GPIO\r
# (segments, digit selects) is updated without touching the others.\r
\r
    .text\r
    .equ TABLE, 0x100           # 16-byte segment table in data memory\r
    .equ STEP_MS, 20            # count up every 20 ms\r
_start:\r
    lui   s0, 0x80000           # GPIO\r
    addi  s2, s0, 0x200         # timer\r
    li    t0, 0x000FFF00\r
    sw    t0, 8(s0)             # DIR: segments and digit selects are outputs\r
\r
    # segment patterns 0..F (bit 0 = a ... bit 6 = g)\r
    li    t1, TABLE\r
    li t0, 0x3F\r
    sb t0, 0(t1)\r
    li t0, 0x06\r
    sb t0, 1(t1)\r
    li t0, 0x5B\r
    sb t0, 2(t1)\r
    li t0, 0x4F\r
    sb t0, 3(t1)\r
    li t0, 0x66\r
    sb t0, 4(t1)\r
    li t0, 0x6D\r
    sb t0, 5(t1)\r
    li t0, 0x7D\r
    sb t0, 6(t1)\r
    li t0, 0x07\r
    sb t0, 7(t1)\r
    li t0, 0x7F\r
    sb t0, 8(t1)\r
    li t0, 0x6F\r
    sb t0, 9(t1)\r
    li t0, 0x77\r
    sb t0, 10(t1)\r
    li t0, 0x7C\r
    sb t0, 11(t1)\r
    li t0, 0x39\r
    sb t0, 12(t1)\r
    li t0, 0x5E\r
    sb t0, 13(t1)\r
    li t0, 0x79\r
    sb t0, 14(t1)\r
    li t0, 0x71\r
    sb t0, 15(t1)\r
\r
    # timer: 1 ms per COUNT step\r
    sw    x0, 0(s2)             # CTRL = 0\r
    li    t0, 11999\r
    sw    t0, 16(s2)            # PRESCALE\r
    sw    x0, 4(s2)             # COUNT = 0\r
    li    t0, 1\r
    sw    t0, 0(s2)             # CTRL.EN = 1\r
\r
    li    s3, 0                 # counter\r
    li    s4, 0                 # digit being shown\r
    li    s5, 0                 # ms since the last count\r
loop:\r
    lw    t0, 4(s2)             # wait for the next 1 ms step\r
wait:\r
    lw    t1, 4(s2)\r
    beq   t1, t0, wait\r
\r
    sb    x0, 2(s0)             # all digits off while the segments change\r
    li    t2, 3\r
    sub   t2, t2, s4\r
    slli  t2, t2, 2             # DIG0 shows the top nibble\r
    srl   t3, s3, t2\r
    andi  t3, t3, 15\r
    li    t4, TABLE\r
    add   t3, t3, t4\r
    lbu   t3, 0(t3)\r
    sb    t3, 1(s0)             # segments\r
    li    t4, 1\r
    sll   t4, t4, s4\r
    sb    t4, 2(s0)             # select digit s4\r
\r
    addi  s4, s4, 1\r
    andi  s4, s4, 3\r
    addi  s5, s5, 1\r
    li    t5, STEP_MS\r
    blt   s5, t5, loop\r
    li    s5, 0\r
    addi  s3, s3, 1\r
    j     loop\r
`,"./examples/tft.S":`# tft.S - ST7735 128 x 160 TFT over bit-banged SPI: colour bars and a square\r
#\r
# Pins (approved pin plan), all in GPIO byte 3, written with sb 3(gpio):\r
#   bit 24 SCK  bit 25 MOSI  bit 26 CS (low = selected)  bit 27 DC (0 = command)\r
#   bit 28 RST (low = reset)  bit 29 backlight\r
# In byte 3 that is: SCK 0x01, MOSI 0x02, CS 0x04, DC 0x08, RST 0x10, BL 0x20.\r
# s6 holds the current value of byte 3 (SCK and MOSI low).\r
# SPI mode 0, MSB first: MOSI is set while SCK is low, sampled on the rising edge.\r
\r
    .text\r
    .equ COLORS, 0x100          # 8 halfword colours in data memory\r
    .equ DELAY_120MS, 720000    # busy loop: 2 clocks per pass at 12 MHz\r
_start:\r
    lui   s0, 0x80000           # GPIO\r
    li    t0, 0x3F000000\r
    sw    t0, 8(s0)             # DIR: TFT pins are outputs\r
\r
    # colours (RGB565): red green blue yellow cyan magenta white grey\r
    li    t1, COLORS\r
    li t0, 0xF800\r
    sh t0, 0(t1)\r
    li t0, 0x07E0\r
    sh t0, 2(t1)\r
    li t0, 0x001F\r
    sh t0, 4(t1)\r
    li t0, 0xFFE0\r
    sh t0, 6(t1)\r
    li t0, 0x07FF\r
    sh t0, 8(t1)\r
    li t0, 0xF81F\r
    sh t0, 10(t1)\r
    li t0, 0xFFFF\r
    sh t0, 12(t1)\r
    li t0, 0x8410\r
    sh t0, 14(t1)\r
\r
    # hardware reset: RST low, then high; backlight on, CS high\r
    li    s6, 0x24              # BL + CS, RST low\r
    sb    s6, 3(s0)\r
    li    a1, 12000\r
    jal   ra, delay\r
    li    s6, 0x34              # BL + RST + CS\r
    sb    s6, 3(s0)\r
    li    a1, DELAY_120MS\r
    jal   ra, delay\r
    li    s6, 0x30              # select the display: CS low\r
\r
    li a0, 0x01                 # SWRESET\r
    jal s7, cmd\r
    li a1, DELAY_120MS\r
    jal ra, delay\r
    li a0, 0x11                 # SLPOUT\r
    jal s7, cmd\r
    li a1, DELAY_120MS\r
    jal ra, delay\r
    li a0, 0x3A                 # COLMOD: 16 bits per pixel\r
    jal s7, cmd\r
    li a0, 0x05\r
    jal s8, data\r
    li a0, 0x36                 # MADCTL: default orientation\r
    jal s7, cmd\r
    li a0, 0x00\r
    jal s8, data\r
    li a0, 0x29                 # DISPON\r
    jal s7, cmd\r
\r
    # 8 horizontal bars of 20 rows\r
    li    s3, 0                 # bar\r
bar:\r
    li    a2, 0                 # columns 0..127\r
    li    a3, 127\r
    slli  a4, s3, 4\r
    slli  t0, s3, 2\r
    add   a4, a4, t0            # first row = bar * 20\r
    addi  a5, a4, 19            # last row\r
    jal   s9, window\r
    slli  t0, s3, 1\r
    li    t1, COLORS\r
    add   t0, t0, t1\r
    lhu   s4, 0(t0)             # colour\r
    li    s5, 2560              # 128 x 20 pixels\r
    jal   s10, fill\r
    addi  s3, s3, 1\r
    li    t0, 8\r
    blt   s3, t0, bar\r
\r
    # a black 40 x 40 square in the middle\r
    li    a2, 44\r
    li    a3, 83\r
    li    a4, 60\r
    li    a5, 99\r
    jal   s9, window\r
    li    s4, 0x0000\r
    li    s5, 1600\r
    jal   s10, fill\r
end:\r
    j     end\r
\r
# ---------- helpers (each returns through its own link register) ----------\r
# window: columns a2..a3, rows a4..a5, then RAMWR; returns through s9\r
window:\r
    li a0, 0x2A                 # CASET\r
    jal s7, cmd\r
    srli a0, a2, 8\r
    jal s8, data\r
    andi a0, a2, 0xFF\r
    jal s8, data\r
    srli a0, a3, 8\r
    jal s8, data\r
    andi a0, a3, 0xFF\r
    jal s8, data\r
    li a0, 0x2B                 # RASET\r
    jal s7, cmd\r
    srli a0, a4, 8\r
    jal s8, data\r
    andi a0, a4, 0xFF\r
    jal s8, data\r
    srli a0, a5, 8\r
    jal s8, data\r
    andi a0, a5, 0xFF\r
    jal s8, data\r
    li a0, 0x2C                 # RAMWR\r
    jal s7, cmd\r
    jalr x0, 0(s9)\r
\r
# fill: s5 pixels of colour s4; returns through s10\r
fill:\r
    srli a0, s4, 8\r
    jal  s8, data\r
    andi a0, s4, 0xFF\r
    jal  s8, data\r
    addi s5, s5, -1\r
    bnez s5, fill\r
    jalr x0, 0(s10)\r
\r
# cmd: byte a0 with DC = 0; returns through s7\r
cmd:\r
    andi s6, s6, 0x37           # DC = 0\r
    jal  ra, spi_byte\r
    jalr x0, 0(s7)\r
\r
# data: byte a0 with DC = 1; returns through s8\r
data:\r
    ori  s6, s6, 0x08           # DC = 1\r
    jal  ra, spi_byte\r
    jalr x0, 0(s8)\r
\r
# spi_byte: send a0, MSB first; returns through ra\r
spi_byte:\r
    li   t4, 7\r
spi_bit:\r
    srl  t5, a0, t4\r
    andi t5, t5, 1\r
    slli t5, t5, 1              # MOSI = bit 1 of byte 3\r
    andi t6, s6, 0x3C           # SCK = 0, MOSI = 0\r
    or   t6, t6, t5\r
    sb   t6, 3(s0)              # MOSI set, SCK low\r
    ori  t6, t6, 0x01\r
    sb   t6, 3(s0)              # SCK high: the display samples MOSI\r
    addi t4, t4, -1\r
    bgez t4, spi_bit\r
    andi t6, s6, 0x3C\r
    sb   t6, 3(s0)              # SCK low\r
    ret\r
\r
# delay: a1 passes of 2 instructions; returns through ra\r
delay:\r
    addi a1, a1, -1\r
    bnez a1, delay\r
    ret\r
`});for(let[e,t]of Object.entries(nr).sort())tr.push({name:`example: `+V(e),source:t});var H=e=>(e>>>0).toString(16).padStart(8,`0`),rr=e=>(e&255).toString(16).padStart(2,`0`),ir=(e,t)=>(e>>>0).toString(2).padStart(t,`0`),ar=e=>e.replace(/&/g,`&amp;`).replace(/</g,`&lt;`),or=`zero.ra.sp.gp.tp.t0.t1.t2.s0.s1.a0.a1.a2.a3.a4.a5.a6.a7.s2.s3.s4.s5.s6.s7.s8.s9.s10.s11.t3.t4.t5.t6`.split(`.`),sr=[1,10,100,1e3,1e4,1e5,1/0];function U(e){let t=document.getElementById(e);if(!t)throw Error(`missing #${e}`);return t}function cr(e){return Number.isFinite(e)?e>=1e6?(e/1e6).toFixed(2)+`M`:e>=1e3?(e/1e3).toFixed(e>=1e4?0:1)+`k`:Math.round(e).toString():`max`}U(`app`).innerHTML=`
<header>
  <h1>RV32I <span>Single-Cycle SoC Simulator</span></h1>
  <div class="chips">
    <span class="chip">cycle <b id="cycle">0</b></span>
    <span class="chip">time <b id="time">0</b></span>
    <span class="chip" id="rateChip">speed <b id="rate">-</b></span>
    <span class="chip state" id="mode">paused</span>
    <button id="themeBtn" class="btn help-btn" title="Switch between dark and light mode">Light</button>
    <button id="helpBtn" class="btn help-btn" title="Help (Esc closes)">Help</button>
  </div>
</header>
<main>
  <section class="panel diagpanel">
    <div class="tabs">
      <div class="seg"><button id="tabCore" class="sel">Core</button><button id="tabSoc">SoC</button></div>
      <label class="toggle"><input id="hlOn" type="checkbox" checked> Dim unused parts</label>
      <span class="hint">Click a block for details. Hover a wire for its name.</span>
    </div>
    <div class="diagwrap">
      <div id="diagram"></div>
      <div id="details"></div>
    </div>
    <div class="controls">
      <div class="group">
        <button id="reset" class="btn" title="Press rst_n for 3 clocks (data memory is kept)">Reset</button>
        <button id="step" class="btn" title="One clock = one instruction">Step</button>
        <button id="run" class="btn primary">Run</button>
        <button id="ff" class="btn" title="As fast as possible until a stop condition">Fast-forward</button>
      </div>
      <div class="group">
        <span class="lbl">Speed</span>
        <input id="speed" type="range" min="0" max="${sr.length-1}" value="3">
        <span id="speedLabel" class="val"></span><span class="lbl">clk/s</span>
      </div>
      <div class="group">
        <span class="lbl">Stop on</span>
        <label class="toggle"><input id="stopUart" type="checkbox"> UART byte</label>
        <label class="toggle"><input id="stopGpio" type="checkbox"> GPIO change</label>
        <span id="bpInfo" class="lbl"></span>
      </div>
      <span id="reason" class="reason"></span>
    </div>
  </section>

  <div class="lower">
    <section class="panel program">
      <div class="phead">
        <h2>Program</h2>
        <select id="prog"></select>
        <div class="seg"><button id="tabCode">Code</button><button id="tabList" class="sel">Listing</button></div>
      </div>
      <div id="codeView" hidden>
        <textarea id="code" spellcheck="false"></textarea>
        <div class="row">
          <button id="asmBtn" class="btn primary">Assemble and load</button>
          <span id="asmMsg" class="lbl"></span>
        </div>
        <div id="asmErr"></div>
      </div>
      <div id="listView">
        <div id="listing"></div>
        <p class="hint">Click a line to set or clear a breakpoint.</p>
      </div>
    </section>

    <section class="panel">
      <h2>Register file</h2>
      <div id="regs" class="regs"></div>
    </section>

    <section class="panel">
      <h2>Board</h2>
      <div class="boardrow">
        <div class="leds" id="leds"></div>
        <button id="btn" class="btn" title="gpio[6], pressed = 0 (DIR bit 6 must be 0)">Button</button>
      </div>
      <h2>Attached to the GPIO</h2>
      <div class="row attach">
        <label class="toggle"><input id="attSeg" type="checkbox" checked> 7-segment (gpio[19:8])</label>
        <label class="toggle"><input id="attTft" type="checkbox" checked> ST7735 TFT (gpio[29:24])</label>
      </div>
      <div class="devices">
        <div id="segBox"><div id="seg"></div></div>
        <div id="tftBox"><canvas id="tft" width="128" height="160"></canvas><div id="tftStatus" class="lbl"></div></div>
      </div>
      <h2>UART terminal</h2>
      <pre id="term"></pre>
      <div class="row"><input id="sendText" placeholder="type and press Enter to send"><button id="clearTerm" class="btn">Clear</button></div>
      <details>
        <summary>Peripheral registers</summary>
        <table id="periph"></table>
      </details>
    </section>
  </div>

  <section class="panel">
    <div class="phead">
      <h2>Data memory</h2>
      <span class="lbl">256 words at 0x0000_0000 | yellow = changed since the last update | outlined = accessed this cycle</span>
    </div>
    <div id="dmem" class="mem"></div>
  </section>
</main>`;var W=null,G=new ln(U(`diagram`),U(`details`)),lr={core:U(`tabCore`),soc:U(`tabSoc`)},ur=e=>{lr.core.classList.toggle(`sel`,e===`core`),lr.soc.classList.toggle(`sel`,e===`soc`)};G.onSwitch=ur;for(let e of[`core`,`soc`])lr[e].onclick=()=>{G.show(e),ur(e)};U(`hlOn`).onchange=e=>{G.dim=e.target.checked,W&&G.update(W)};var dr=new Worker(new URL(new URL(`worker-BB186h1w.js`,import.meta.url).href,``+import.meta.url),{type:`module`}),K=e=>dr.postMessage(e),q=U(`code`),J=U(`prog`),ei={program1:`Basic: ADD, ADDI, x0 stays 0 (program1)`,program2:`ALU and memory test (program2)`,program3:`Control flow: loop, branches, JAL, JALR (program3)`,program4:`I/O test: GPIO, timer, UART (program4)`,program5:`Fibonacci over UART (program5)`,"example: sevenseg":`7-segment hex counter (sevenseg.S)`,"example: tft":`TFT colour bars (tft.S)`};for(let e of tr)J.add(new Option(ei[e.name]??e.name,e.name));J.add(new Option(`Custom Program`,`custom`));var ti=`# My program: count on the LEDs (gpio[5:0], active low)
    .text
    lui   t0, 0x80000         # GPIO base 0x8000_0000
    li    t1, 0x3F
    sw    t1, 8(t0)           # DIR: pins 5..0 are outputs
    li    a0, 0               # counter
loop:
    not   t2, a0              # LEDs are active low
    sw    t2, 0(t0)           # OUT
    addi  a0, a0, 1
    j     loop
`,ni=new Uint32Array,ri=[],ii=[],Y=new Set;function X(e){U(`codeView`).hidden=e!==`code`,U(`listView`).hidden=e!==`list`,U(`tabCode`).classList.toggle(`sel`,e===`code`),U(`tabList`).classList.toggle(`sel`,e===`list`)}U(`tabCode`).onclick=()=>X(`code`),U(`tabList`).onclick=()=>X(`list`);function ai(){let e=le(q.value),t=U(`asmErr`);return e.errors.length?(t.innerHTML=e.errors.map(e=>`<div class="err">line ${e.line}: ${ar(e.msg)}</div>`).join(``),U(`asmMsg`).textContent=`${e.errors.length} error${e.errors.length>1?`s`:``}, nothing loaded`,X(`code`),!1):(t.innerHTML=``,U(`asmMsg`).textContent=`${e.words.length} words loaded`,ni=e.words,ri=e.lines,ii=q.value.split(/\r?\n/),Y.clear(),Z(),U(`term`).textContent=``,U(`reason`).textContent=``,si(),K({type:`load`,words:ni}),!0)}function oi(){let e=J.value;q.value=e===`custom`?ti:tr.find(t=>t.name===e)?.source??``,ai()}J.onchange=oi,U(`asmBtn`).onclick=()=>{ai()&&X(`list`)},q.oninput=()=>{J.value!==`custom`&&(J.value=`custom`),ti=q.value,U(`asmMsg`).textContent=`edited: press Assemble and load`},q.onkeydown=e=>{if(e.key===`Tab`){e.preventDefault();let t=q.selectionStart,n=q.selectionEnd;q.setRangeText(`    `,t,n,`end`),q.dispatchEvent(new Event(`input`))}e.key===`Enter`&&(e.ctrlKey||e.metaKey)&&(e.preventDefault(),ai()&&X(`list`))};function si(){let e=U(`listing`);e.innerHTML=``,ni.forEach((t,n)=>{let r=n*4,i=document.createElement(`div`);i.className=`line`,i.dataset.addr=String(r);let a=ri[n]??0,o=n===0||ri[n-1]!==a?(ii[a-1]??``).replace(/#.*$/,``).trim():`  (continued)`;i.innerHTML=`<span class="a">${H(r).slice(5)}</span><span class="s">${ar(o)}</span><span class="d">${ar(l(t,r))}</span>`,i.title=`${H(t)}  ${l(t,r)}`,i.onclick=()=>{Y.has(r)?Y.delete(r):Y.add(r),i.classList.toggle(`bp`,Y.has(r)),Z()},e.appendChild(i)})}var ci=null;function li(e,t){ci?.classList.remove(`pc`);let n=U(`listing`).querySelector(`[data-addr="${e}"]`);if(n&&(n.classList.add(`pc`),t&&!U(`listView`).hidden)){let e=U(`listing`),t=n.offsetTop-e.offsetTop;(t<e.scrollTop||t+n.offsetHeight>e.scrollTop+e.clientHeight)&&(e.scrollTop=t-e.clientHeight/3)}ci=n}var ui=()=>sr[Number(U(`speed`).value)]??1e3;function Z(){K({type:`stops`,breakpoints:[...Y],onUartByte:U(`stopUart`).checked,onGpioChange:U(`stopGpio`).checked}),U(`bpInfo`).textContent=Y.size?`${Y.size} breakpoint${Y.size>1?`s`:``}`:``}var Q=()=>{U(`reason`).textContent=``};U(`reset`).onclick=()=>{Q(),K({type:`reset`})},U(`step`).onclick=()=>{Q(),K({type:`step`,clocks:1})},U(`run`).onclick=()=>{W&&W.mode!==`idle`?K({type:`pause`}):(Q(),K({type:`run`,rate:ui()}))},U(`ff`).onclick=()=>{Q(),K({type:`ff`})};var di=U(`speed`),ea=()=>{U(`speedLabel`).textContent=cr(ui())};di.oninput=()=>{ea(),W?.mode===`run`&&K({type:`setRate`,rate:ui()})},ea(),U(`stopUart`).onchange=Z,U(`stopGpio`).onchange=Z;var $=U(`btn`);$.onpointerdown=()=>{$.classList.add(`held`),K({type:`button`,pressed:!0})};var ta=()=>{$.classList.remove(`held`),K({type:`button`,pressed:!1})};$.onpointerup=ta,$.onpointerleave=ta;var na=U(`sendText`);na.onkeydown=e=>{if(e.key!==`Enter`)return;let t=Array.from(na.value,e=>e.charCodeAt(0)&255);t.length&&K({type:`uartSend`,bytes:t}),na.value=``},U(`clearTerm`).onclick=()=>{U(`term`).textContent=``};var ra=[],ia=[];{let e=document.createElement(`table`),t=e.createTHead().insertRow();t.insertCell().textContent=`address`;for(let e=0;e<8;e++)t.insertCell().textContent=`+`+(e*4).toString(16).toUpperCase();let n=e.createTBody();for(let e=0;e<32;e++){let t=n.insertRow();t.insertCell().textContent=`0x`+H(e*8*4);for(let n=0;n<8;n++){let r=t.insertCell();r.textContent=`00000000`,r.title=`0x`+H((e*8+n)*4),ra.push(r)}}U(`dmem`).appendChild(e)}function aa(e){let t=e.now,n=de(t.dmemAddr),r=(t.dmemRead||t.dmemByteEn!==0)&&n.ram?t.dmemAddr>>>2&255:-1;e.dmem.forEach((e,t)=>{let n=ra[t];if(!n)return;let i=H(e);n.textContent!==i&&(n.textContent=i),n.classList.toggle(`changed`,ia.length>0&&ia[t]!==e),n.classList.toggle(`zero`,e===0),n.classList.toggle(`access`,t===r)}),ia=e.dmem}var oa=[`8,4 36,4 31,9 13,9`,`37,6 37,34 32,31 32,11`,`37,38 37,66 32,61 32,41`,`8,68 36,68 31,63 13,63`,`7,38 12,41 12,61 7,66`,`7,6 12,11 12,31 7,34`,`9,36 13,33 31,33 35,36 31,39 13,39`],sa=[];{let e=`http://www.w3.org/2000/svg`,t=document.createElementNS(e,`svg`);t.setAttribute(`viewBox`,`0 0 206 76`),t.setAttribute(`class`,`seg7`);for(let n=0;n<4;n++){let r=document.createElementNS(e,`g`);r.setAttribute(`transform`,`translate(${n*50+4},2)`);for(let t of oa){let n=document.createElementNS(e,`polygon`);n.setAttribute(`points`,t),r.appendChild(n),sa.push(n)}let i=document.createElementNS(e,`circle`);i.setAttribute(`cx`,`43`),i.setAttribute(`cy`,`66`),i.setAttribute(`r`,`3`),r.appendChild(i),sa.push(i),t.appendChild(r)}U(`seg`).appendChild(t)}var ca=U(`tft`).getContext(`2d`),la=ca?ca.createImageData(128,160):null,ua=new Uint16Array(20480);function da(e){let t=e.devices;if(U(`segBox`).hidden=!t.sevenSegOn,U(`tftBox`).hidden=!t.tftOn,t.sevenSegOn){let e=t.seg.some(e=>e>0)?4:1;sa.forEach((n,r)=>{let i=Math.min(1,(t.seg[r]??0)*e);n.classList.toggle(`on`,i>.02),n.style.opacity=i>.02?String(.35+.65*i):``})}if(t.tftOn&&ca&&la){t.fb&&(ua=t.fb);let e=t.tftStatus.startsWith(`on`),n=t.tftStatus.includes(`inverted`),r=la.data;for(let i=0;i<20480;i++){let a,o,s;if(!e)a=o=s=t.tftStatus===`backlight off`?0:225;else{let e=ua[i]??0;n&&(e=~e&65535),a=(e>>>11&31)*255/31,o=(e>>>5&63)*255/63,s=(e&31)*255/31}r[i*4]=a,r[i*4+1]=o,r[i*4+2]=s,r[i*4+3]=255}ca.putImageData(la,0,0),U(`tftStatus`).textContent=`${t.tftStatus} | ${t.tftBytes.toLocaleString(`en-US`)} bytes received`}}var eo=()=>K({type:`attach`,sevenSeg:U(`attSeg`).checked,tft:U(`attTft`).checked});U(`attSeg`).onchange=eo,U(`attTft`).onchange=eo;var to=Array(32).fill(0);function no(e){var t;U(`cycle`).textContent=e.cycle.toLocaleString(`en-US`),U(`time`).textContent=(t=e.cycle/et)<.001?(t*1e6).toFixed(2)+` us`:t<1?(t*1e3).toFixed(3)+` ms`:t.toFixed(4)+` s`,U(`rate`).textContent=e.mode===`idle`?`-`:cr(e.speed)+` clk/s`;let n=U(`mode`);n.textContent=e.rst?`reset`:e.mode===`idle`?`paused`:e.mode===`run`?`running`:`fast-forward`,n.dataset.state=e.rst?`reset`:e.mode;let r=e.mode!==`idle`;U(`run`).textContent=r?`Pause`:`Run`,U(`ff`).toggleAttribute(`disabled`,r),U(`step`).toggleAttribute(`disabled`,r),li(e.pc,e.mode!==`ff`);let i=``;for(let t=0;t<32;t++){let n=e.regs[t]??0,r=(n===to[t]?``:` changed`)+(e.now.regWriteEn&&e.now.rd===t&&t!==0?` dest`:``);i+=`<div class="reg${r}" title="x${t} = ${n|0} (signed), ${n>>>0} (unsigned)"><span class="n">x${t}</span><span class="abi">${or[t]}</span><span class="v">${H(n)}</span></div>`}U(`regs`).innerHTML=i,to=e.regs,aa(e);let a=``;for(let t=0;t<6;t++)a+=`<div class="led ${e.gpio.leds>>>t&1?`on`:``}" title="gpio[${t}]"></div>`;if(U(`leds`).innerHTML=a,da(e),e.txBytes.length){let t=U(`term`);t.textContent+=e.txBytes.map(e=>e===10||e===13||e===9||e>=32&&e<127?String.fromCharCode(e):`<${rr(e)}>`).join(``).replace(/\r\n?/g,`
`),t.textContent.length>2e4&&(t.textContent=t.textContent.slice(-15e3)),t.scrollTop=t.scrollHeight}let o=e.uart,s=e.timer,c=e.gpio,l=e=>e?`1`:`0`,u=(e,t)=>`<tr><td>${e}</td><td>${t}</td></tr>`;U(`periph`).innerHTML=[u(`GPIO OUT / DIR`,`${H(c.out)} / ${H(c.dir)}`),u(`GPIO pads [6:0]`,ir(c.pads,7)),u(`UART status`,`TX_BUSY ${l(o.txBusy)}  RX_VALID ${l(o.rxValid)}  OVR ${l(o.rxOverrun)}`),u(`UART baud`,`${o.baud} (${o.clksPerBit} clk/bit)`),u(`TIMER CTRL / MATCH`,`${H(s.ctrl)} / ${l(s.match)}`),u(`TIMER COUNT / CMP`,`${H(s.count)} / ${H(s.cmp)}`),u(`TIMER PRESCALE`,H(s.prescale))].join(``)}dr.onmessage=e=>{let t=e.data;t.type===`snapshot`?(W=t.snap,no(t.snap),G.update(t.snap)):U(`reason`).textContent=`Stopped: `+t.reason},function(e){let t=document.createElement(`div`);t.className=`help-overlay`,t.hidden=!0,t.innerHTML=`
    <div class="help-panel" role="dialog" aria-label="Help">
      <div class="help-head">
        <h2>Help</h2>
        <input class="help-search" type="search" placeholder="Search: a block, signal, register or panel">
        <button class="close" title="Close (Esc)">×</button>
      </div>
      <div class="help-body">
        <nav class="help-toc"></nav>
        <div class="help-content"></div>
      </div>
    </div>`,document.body.appendChild(t);let n=t.querySelector(`.help-toc`),r=t.querySelector(`.help-content`),i=t.querySelector(`.help-search`),a=[];for(let e of un){let t=document.createElement(`section`);t.innerHTML=`<h3>${e.title}</h3>${e.html}`,r.appendChild(t);let i=document.createElement(`button`);i.textContent=e.title,i.onclick=()=>t.scrollIntoView({block:`start`}),n.appendChild(i),a.push({s:e,sec:t,link:i,text:t.textContent?.toLowerCase()??``})}let o=document.createElement(`p`);o.className=`hint`,o.textContent=`Nothing found.`,r.appendChild(o);let s=()=>{let e=i.value.trim().toLowerCase(),t=0;for(let n of a){let r=e===``||n.text.includes(e)||n.s.title.toLowerCase().includes(e);n.sec.hidden=!r,n.link.hidden=!r,r&&t++,n.sec.querySelectorAll(`tr, li`).forEach(t=>t.classList.toggle(`hit`,e!==``&&(t.textContent??``).toLowerCase().includes(e)))}o.hidden=t>0,r.scrollTop=0};i.oninput=s,s();let c=()=>{t.hidden=!1,i.focus(),i.select()},l=()=>{t.hidden=!0,e.focus()};e.onclick=c,t.querySelector(`.close`).onclick=l,t.addEventListener(`click`,e=>{e.target===t&&l()}),document.addEventListener(`keydown`,e=>{e.key===`Escape`&&!t.hidden&&(e.preventDefault(),l())})}(U(`helpBtn`));function ro(e){document.documentElement.dataset.theme=e,U(`themeBtn`).textContent=e===`dark`?`Light`:`Dark`;try{localStorage.setItem(`rv32i-theme`,e)}catch{}}var io=null;try{io=localStorage.getItem(`rv32i-theme`)}catch{io=null}ro(io===`light`?`light`:`dark`),U(`themeBtn`).onclick=()=>ro(document.documentElement.dataset.theme===`light`?`dark`:`light`),oi();