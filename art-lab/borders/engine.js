const SC=159.39208,ORG=[900*3.984802,7900*3.984802];
const SCENES={stone_sand:[19565,48655],three:[27474,46644],burnt:[44070,57430]};
function makeEngine(cv){
  const gl=cv.getContext('webgl2',{antialias:false,preserveDrawingBuffer:true});if(!gl)return null;
  const sh=(t,s)=>{const o=gl.createShader(t);gl.shaderSource(o,s);gl.compileShader(o);if(!gl.getShaderParameter(o,gl.COMPILE_STATUS))console.log('SHADER',gl.getShaderInfoLog(o));return o};
  const p=gl.createProgram();gl.attachShader(p,sh(gl.VERTEX_SHADER,`#version 300 es
  void main(){vec2 v=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(v*2.-1.,0,1);}`));gl.attachShader(p,sh(gl.FRAGMENT_SHADER,FRAG));gl.linkProgram(p);gl.useProgram(p);
  gl.bindVertexArray(gl.createVertexArray());
  const U=n=>gl.getUniformLocation(p,n),T={};
  const load=(k,lin)=>new Promise(r=>{const i=new Image();i.onload=()=>{const t=gl.createTexture();gl.bindTexture(gl.TEXTURE_2D,t);
    gl.pixelStorei(gl.UNPACK_COLORSPACE_CONVERSION_WEBGL,gl.NONE);
    gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,i);const f=lin?gl.LINEAR:gl.NEAREST;
    gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,f);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,f);
    const w=(k=='noise'||k=='grain'||k=='shapes')?gl.REPEAT:gl.CLAMP_TO_EDGE;gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,w);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,w);
    T[k]=t;r()};i.src=A[k]});
  const bind=(u,k,n)=>{gl.activeTexture(gl.TEXTURE0+u);gl.bindTexture(gl.TEXTURE_2D,T[k]);gl.uniform1i(U(n),u)};
  return {ready:Promise.all(Object.keys(A).map(k=>load(k,k=='noise'))),
    draw(scene,style,cx,cy,zoom){
      const plate=scene=='plate',c=plate?[63*SC/2,54*SC/2]:SCENES[scene];
      gl.viewport(0,0,cv.width,cv.height);
      bind(0,plate?'plate':'ids','ids');bind(1,'noise','noise');bind(2,'grain','grain');bind(4,'shapes','shapes');
      if(!plate)bind(3,(style==0?'today_':'things_')+scene,'layer');else gl.uniform1i(U('layer'),2);
      gl.uniform2f(U('cam'),cx,cy);gl.uniform2f(U('res'),cv.width,cv.height);gl.uniform1f(U('zoom'),zoom);gl.uniform1f(U('texel'),SC);
      gl.uniform2f(U('mapO'),plate?0:ORG[0],plate?0:ORG[1]);gl.uniform2f(U('sceneO'),c[0]-1800,c[1]-1400);gl.uniform2f(U('sceneS'),3600,2800);
      gl.uniform1i(U('style'),style);gl.uniform1i(U('hasLayer'),plate?0:1);
      gl.drawArrays(gl.TRIANGLES,0,3);}};
}
