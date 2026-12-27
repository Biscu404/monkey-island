const FRAG=`#version 300 es
precision highp float; precision highp int; precision highp sampler2D;
uniform sampler2D shapes,ids,noise,grain,layer;      // layer: things (premultiplied) or the picture of today
uniform vec2 cam,res,mapO,sceneO,sceneS; uniform float zoom,texel; uniform int style,hasLayer;
out vec4 O;
const vec3 PAL[13]=vec3[13](vec3(224,200,146),vec3(122,124,86),vec3(93,117,86),vec3(194,180,104),vec3(134,168,80),
 vec3(76,102,64),vec3(163,178,114),vec3(111,154,92),vec3(143,152,146),vec3(214,190,138),vec3(234,223,180),vec3(187,167,114),vec3(160,150,134));
// which ground lies on top: sands, stone, ash, dry grass ... old forest
const float RANK[13]=float[13](0.,5.,9.,6.,8.,10.,7.,8.5,3.,1.,.5,2.,4.);
float hi,lo;                                     // the highest and lowest ground around: the upper one gives a border its shape
int I[4]; float Wt[4],L[4],Gy[4]; int N; bool dummy;
float h1(vec2 p){p=fract(p*vec2(.1031,.1137));p+=dot(p,p.yx+33.33);return fract((p.x+p.y)*p.x*7.13);}
void gather(vec2 p){                             // how much of each ground lies around p (smooth, any direction)
  vec2 t=(p-mapO)/texel,b=floor(t),f=t-b-.5; N=0; ivec2 mx=textureSize(ids,0)-1; int R=style==1?1:2; float sg=style==1?1.9:style>=3?.55:.55,tot=0.;
  for(int k=0;k<4;k++){I[k]=-1;Wt[k]=0.;L[k]=0.;Gy[k]=0.;}
  for(int j=-R;j<=R;j++)for(int i=-R;i<=R;i++){
    vec2 d=vec2(i,j)-f; float e=exp(-dot(d,d)*sg),w=max(0.,e-(R==1?.014:.033)); if(w<=0.)continue; tot+=w;
    vec4 c=texelFetch(ids,clamp(ivec2(b)+ivec2(i,j),ivec2(0),mx),0)*255.; int id=int(c.r+.5);
    for(int k=0;k<4;k++){ if(I[k]==id||I[k]<0){ if(I[k]<0)N=k+1; I[k]=id;Wt[k]+=w;L[k]+=w*c.g/200.;Gy[k]+=2.*sg*d.y*e/texel;break;} }
  }
  hi=-1.;lo=99.; for(int k=0;k<N;k++){float r=RANK[I[k]];hi=max(hi,r);lo=min(lo,r);}
  for(int k=0;k<4;k++){Wt[k]/=tot;L[k]/=tot;Gy[k]/=tot;}
}
bool leafy(int id){return RANK[id]>=5.;}
vec3 nz(vec2 p){return texture(noise,p/2048.).rgb-.5;}
vec2 warp(vec2 p){ vec3 a=nz(p),b=nz(p.yx+vec2(731.,317.)); return p+vec2(a.r,b.r)*330.+vec2(a.g,b.g)*90.; }
// per ground bumps, so three grounds meeting still make clean shapes
float bump(int id,vec2 p){ float r=RANK[id]; if(r<=lo||(r<5.&&hi>=5.&&r>=3.)) return 0.;
  vec2 o=vec2(float(id)*173.,float(id)*311.); vec3 a=nz(p+o),sh=texture(shapes,p/1024.).rgb-.5; float k=style==1?.6:1.;
  if(id==8) return (sh.r*.80+a.g*.22)*(style==1?.4:1.);          // stone breaks into slabs
  if(id==12) return (sh.g*.42+a.g*.5)*k;          // ash into crumbs
  float t=leafy(id)?sh.b*.12:0.;                  // green into small tufts
  if(style==1) return a.g*.34+a.b*.18+t;
  vec3 c=nz(p*.8+o.yx+77.);
  return (style==3? a.g*.42+a.b*.22 : a.g*.66+c.b*1.05)+t; }
int pick(vec2 p,float dy){ int r=0;float m=-9.; for(int k=0;k<N;k++){float v=Wt[k]+Gy[k]*dy+bump(I[k],p+vec2(0.,dy)); if(v>m){m=v;r=k;}} return r; }
// colours are mixed as the eye sees them, so nothing in between turns muddy
vec3 lab(vec3 c){ c=pow(c/255.,vec3(2.2)); vec3 m=vec3(dot(c,vec3(.4122,.5363,.0515)),dot(c,vec3(.2119,.6807,.1074)),dot(c,vec3(.0883,.2817,.63))); m=pow(m,vec3(1./3.));
  return vec3(dot(m,vec3(.2105,.7936,-.0041)),dot(m,vec3(1.978,-2.4286,.4506)),dot(m,vec3(.0259,.7828,-.8087))); }
vec3 rgb(vec3 l){ vec3 m=vec3(l.x+.3963*l.y+.2158*l.z,l.x-.1056*l.y-.0639*l.z,l.x-.0895*l.y-1.2915*l.z); m=m*m*m;
  return 255.*pow(max(vec3(dot(m,vec3(4.0767,-3.3077,.231)),dot(m,vec3(-1.2685,2.6097,-.3413)),dot(m,vec3(-.0042,-.7034,1.7076))),0.),vec3(1./2.2)); }
float ST=6.;                                       // five stages between "nothing" and "all of it"
// a mark: a small tuft of grass or a chip of stone in the colour of the stage next to it
float mark(vec2 a,int id){ float r=0.; vec2 cs=vec2(15.,11.);
  for(int j=0;j<=1;j++)for(int i=-1;i<=1;i++){ vec2 c=floor(a/cs)+vec2(i,j); float h=h1(c+float(id)*7.+3.); if(h<.66)continue;
    vec2 at=floor((c+vec2(h1(c+19.),h1(c+41.))*.8)*cs),d=a-at; float up=h>.83?1.:-1.;
    if(leafy(id)){ float H=2.+floor(h1(vec2(at.x+d.x,at.y))*4.); if(abs(d.x)<=3.&&mod(d.x+4.,2.)<1.&&d.y<=0.&&d.y>-H||abs(d.x)<=2.&&d.y==0.)r=up; }
    else { float R=1.5+2.5*h1(c+67.); if(abs(d.x)*.7+abs(d.y+1.)*1.3+.4*h1(at)*d.x<R)r=up; } }
  return r; }
vec3 stages(vec2 w,vec2 a){ if(style>=5)ST=float(style)+1.;   // style 5, 6, 7 or 9 = that many stages
  bool used[4]=bool[4](false,false,false,false); float acc=0.; vec3 col=vec3(0.); vec3 big=nz(w*.55+vec2(311.,97.)),mid=nz(w+1200.);
  float wid=clamp(1.35+big.g*2.6,1.,2.7);           // the strip is wide in one place and narrow in the next
  for(int n=0;n<N;n++){ int k=-1; float r=99.; for(int j=0;j<N;j++) if(!used[j]&&RANK[I[j]]<r){r=RANK[I[j]];k=j;} used[k]=true;
    int id=I[k]; float li=L[k]/max(Wt[k],1e-6); if(id==0||id==9||id==10)li=max(li,.9); li=floor((li+mid.g*.03)/.015+.5)*.015; vec3 c=lab(PAL[id]*li);
    if(n==0){col=c;acc=Wt[k];continue;}
    float t=Wt[k]/max(acc+Wt[k],1e-6); acc+=Wt[k]; if(t<.004)continue;
    vec2 o=vec2(r*173.,r*311.); vec3 e=nz(w+o),f=nz(w*1.7+o.yx),sh=texture(shapes,(w+o)/1024.).rgb-.5;
    float x=(t-.5)*wid+.5+(e.g*.42+f.g*.22+e.b*.16)*smoothstep(0.,.25,t)*smoothstep(1.,.75,t);
    float edge=smoothstep(0.,.10,t)*smoothstep(1.,.9,t);
    if(leafy(id)) x+=sh.b*.13*edge; else x+=(sh.r*.17+sh.g*.03)*edge;
    if(style>=5){ // now and then a whole patch, further out in the other ground
      vec2 c0=floor(w/430.); for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){ vec2 q=c0+vec2(i,j); float h=h1(q+r*3.); if(h>.34)continue;
        vec2 d=w-(q+vec2(h1(q+11.),h1(q+29.)))*430.; float R=34.+55.*h1(q+53.); float m=1.-length(d*vec2(1.,1.35))/R+e.b*.9+sh.b*.25;
        x+=clamp(m*1.6,0.,1.)*.55*smoothstep(.02,.12,t)*smoothstep(.95,.75,t); } }
    float s=clamp(floor(x*ST+.5),0.,ST);
    if(s>0.&&s<ST) s+=mark(a+o,id);  s=clamp(s,0.,ST)/ST;
    // the new colour comes first, its darkness last: thin growth, not a shadow
    col=vec3(mix(col.x,c.x,c.x<col.x?pow(s,1.7):s),mix(col.yz,c.yz,pow(s,.72)));
  }
  return rgb(col);
}
void main(){
  vec2 scr=vec2(gl_FragCoord.x,res.y-gl_FragCoord.y);
  vec2 w=cam+(scr-res*.5)/zoom; vec2 a=floor(w/2.); w=a*2.+1.;          // whole art pixels
  vec2 lu=(w-sceneO)/sceneS;
  if(style==0){O=vec4(texture(layer,lu).rgb,1.);return;}
  gather(warp(w));
  if(style>=4){ vec3 q=stages(w,a)/255.*texture(grain,a/256.).rgb; if(hasLayer==1&&lu.x>=0.&&lu.y>=0.&&lu.x<=1.&&lu.y<=1.){vec4 t=texture(layer,lu);q=t.rgb+q*(1.-t.a);} O=vec4(q,1.);return; }
  int k=pick(w,0.); int id=I[k]; float shade=1.; vec3 col; 
  float light=L[k]/max(Wt[k],.001);
  // lights inside one area: a few clean steps instead of loose pixels
  light=floor((light+nz(w+900.).g*.035)/.04+.5)*.04; 
  float r0=RANK[id];
  // blades of the greener ground hang over the lower one
  float len=1.+floor(h1(vec2(a.x,7.))*2.5)+floor(pow(h1(vec2(floor(a.x/2.),3.)),2.)*4.);
  int ku=pick(w,-2.*len); float ru=RANK[I[ku]]; bool blade=false;
  if(ru>r0&&leafy(I[ku])){ id=I[ku];k=ku;shade=.86;blade=true; }
  float tone=0.; int o=-1;                      // the in-between strip: how much of the neighbour is mixed in
  if(style>=3){
    float sw=0.; for(int j=0;j<N;j++) if(j!=k){ if(Wt[j]>sw){sw=Wt[j];o=j;}}
    if(o>=0){ float m=Wt[k]-sw+nz(w+400.).g*.55+nz(w+60.).b*.2;    // 0 on the line, grows into the area
      if(RANK[I[o]]>r0) tone=m<.30?.40:m<.66?.20:0.; } }   // thin growth of the greener ground, two steps, then nothing
  if(!blade){
    int ks=pick(w,-2.*len-4.),kr=pick(w,-6.); if(RANK[I[ks]]>r0&&leafy(I[ks])||RANK[I[kr]]>r0&&RANK[I[kr]]>=3.) shade=.89;       // soft shade under the edge
    int kd=pick(w,-3.); if(RANK[I[kd]]<r0&&r0>=3.) shade=1.08;                       // light on the upper rim
  }
  col=PAL[id]; if(o>=0&&!blade) col=mix(col,PAL[I[o]],tone);
  if(id==0||id==10||id==9)light=max(light,.9);
  col=col/255.*light*shade*texture(grain,a/256.).rgb;
  if(hasLayer==1){vec4 t=texture(layer,lu); if(lu.x>=0.&&lu.y>=0.&&lu.x<=1.&&lu.y<=1.) col=t.rgb+col*(1.-t.a);}
  O=vec4(col,1.);
}`;
