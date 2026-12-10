#include "dartai_voxel_sim.h"
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <vector>
namespace {
constexpr uint64_t kMaxVoxels = 1200000;
constexpr size_t kMaxPath = 20000;
bool finite_positive(double v) { return std::isfinite(v) && v > 0.0; }
}
extern "C" int dartai_voxel_simulate(const DartAiVec3* path, size_t count,
 double sx,double sy,double sz,double vs,double radius,DartAiVoxelResult* out) {
 if (!out) return -1;
 *out = {};
 if (!path || count < 1 || count > kMaxPath || !finite_positive(sx) || !finite_positive(sy) ||
     !finite_positive(sz) || !finite_positive(vs) || !finite_positive(radius)) { out->status=-1; return -1; }
 for(size_t i=0;i<count;i++) if(!std::isfinite(path[i].x)||!std::isfinite(path[i].y)||!std::isfinite(path[i].z)){out->status=-1;return -1;}
 unsigned int nx=static_cast<unsigned int>(std::ceil(sx/vs)), ny=static_cast<unsigned int>(std::ceil(sy/vs)), nz=static_cast<unsigned int>(std::ceil(sz/vs));
 uint64_t total=uint64_t(nx)*ny*nz;
 if(!nx||!ny||!nz||total>kMaxVoxels){out->status=-2;return -2;}
 std::vector<uint8_t> stock(static_cast<size_t>(total),1);
 uint64_t removed=0,samples=0;
 // Sample each segment at <= half-voxel spacing; a single point is also evaluated.
 auto cut=[&](const DartAiVec3& p){
   ++samples;
   if(p.x < -radius || p.y < -radius || p.x > sx+radius || p.y > sy+radius || p.z<0 || p.z>sz) return;
   int ix0=std::max(0,int(std::floor((p.x-radius)/vs))), ix1=std::min(int(nx)-1,int(std::floor((p.x+radius)/vs)));
   int iy0=std::max(0,int(std::floor((p.y-radius)/vs))), iy1=std::min(int(ny)-1,int(std::floor((p.y+radius)/vs)));
   int iz0=std::max(0,int(std::floor(p.z/vs))), iz1=int(nz)-1;
   for(int z=iz0;z<=iz1;z++) for(int y=iy0;y<=iy1;y++) for(int x=ix0;x<=ix1;x++){
     double cx=(x+0.5)*vs, cy=(y+0.5)*vs;
     if((cx-p.x)*(cx-p.x)+(cy-p.y)*(cy-p.y)>radius*radius) continue;
     size_t idx=(size_t(z)*ny+size_t(y))*nx+size_t(x);
     if(stock[idx]){stock[idx]=0;++removed;}
   }
 };
 if(count==1) cut(path[0]);
 for(size_t i=1;i<count;i++){
   const auto&a=path[i-1];const auto&b=path[i];
   double dx=b.x-a.x,dy=b.y-a.y,dz=b.z-a.z;
   double len=std::sqrt(dx*dx+dy*dy+dz*dz);
   uint64_t n=std::max<uint64_t>(1,static_cast<uint64_t>(std::ceil(len/(vs*0.5))));
   if(samples+n>2000000){out->status=-3;return -3;}
   for(uint64_t j=0;j<=n;j++){double t=double(j)/n;cut({a.x+dx*t,a.y+dy*t,a.z+dz*t});}
 }
 out->nx=nx;out->ny=ny;out->nz=nz;out->initial_voxels=total;out->removed_voxels=removed;
 out->remaining_voxels=total-removed;out->sampled_positions=samples;out->voxel_size_mm=vs;out->status=0;return 0;
}
extern "C" int dartai_toolpath_aabb_collision(const DartAiVec3* path,size_t count,double radius,
 double length,const DartAiAabb* box,double step,unsigned long long* hits){
 if(hits)*hits=0;
 if(!path||!count||count>kMaxPath||!box||!hits||!finite_positive(radius)||!finite_positive(length)||!finite_positive(step)||
 !std::isfinite(box->min_x)||!std::isfinite(box->min_y)||!std::isfinite(box->min_z)||!std::isfinite(box->max_x)||!std::isfinite(box->max_y)||!std::isfinite(box->max_z)||
 box->min_x>box->max_x||box->min_y>box->max_y||box->min_z>box->max_z)return -1;
 auto test=[&](const DartAiVec3&p){ // cutter is represented as a vertical cylinder below the programmed tip
   double x=std::max(box->min_x,std::min(p.x,box->max_x));
   double y=std::max(box->min_y,std::min(p.y,box->max_y));
   bool radial=(p.x-x)*(p.x-x)+(p.y-y)*(p.y-y)<=radius*radius;
   bool vertical=(p.z-length<=box->max_z && p.z>=box->min_z);
   if(radial&&vertical)++(*hits);
 };
 if(count==1)test(path[0]);
 for(size_t i=1;i<count;i++){auto a=path[i-1],b=path[i];double dx=b.x-a.x,dy=b.y-a.y,dz=b.z-a.z;double len=std::sqrt(dx*dx+dy*dy+dz*dz);uint64_t n=std::max<uint64_t>(1,std::ceil(len/step));if(n>2000000)return -2;for(uint64_t j=0;j<=n;j++){double t=double(j)/n;test({a.x+dx*t,a.y+dy*t,a.z+dz*t});}}
 return 0;
}
