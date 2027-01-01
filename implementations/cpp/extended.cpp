#include <iostream>
#include <vector>
#include <array>
#include <unordered_map>
#include <string>
#include <memory>
#include <functional>
#include <algorithm>
#include <sstream>
#include <cstdint>
#include <chrono>
using I=std::int64_t;
I fib(int n){return n<2?n:fib(n-1)+fib(n-2);}
struct Node{int id;Node *a=nullptr,*b=nullptr;};
struct Receiver{virtual I apply(int i)=0;virtual ~Receiver()=default;};
template<int K>struct R:Receiver{I apply(int i)override{return I(i)+K;}};
I run(int w,int n){I total=0;
 if(w==9)return fib(n);
 if(w==10){std::vector<std::unique_ptr<Node>> v;for(int i=0;i<n;++i)v.push_back(std::make_unique<Node>(Node{i}));for(int i=0;i<n;++i){v[i]->a=v[(i+1)%n].get();v[i]->b=v[(i+7)%n].get();}for(auto& p:v)total+=I(p->a->id)+p->b->id;return total;}
 if(w==11){for(int i=0;i<n;++i){std::string s="item:"+std::to_string(i%1000)+":"+std::to_string(i%97);std::istringstream in(s);std::string tag,a,b;std::getline(in,tag,':');std::getline(in,a,':');std::getline(in,b,':');if(tag!="item")throw std::runtime_error("tag");total+=std::stoi(a)+std::stoi(b)+1;}return total;}
 if(w==12){R<0>a;R<1>b;R<2>c;R<3>d;Receiver* r[]={&a,&b,&c,&d};for(int i=0;i<n;++i)total+=r[i%4]->apply(i);return total;}
 if(w==13){std::array<I,8> sums{};std::vector<std::function<void(int)>> callbacks;for(int k=0;k<8;++k)callbacks.emplace_back([&,k](int i){sums[k]+=I(i)+k;});for(int i=0;i<n;++i)for(auto& cb:callbacks)cb(i);for(auto v:sums)total+=v;return total;}
 if(w==14){struct Point{int id,x,y;};std::unordered_map<int,std::vector<Point>> buckets;for(int i=0;i<n;++i){int x=i%256,y=i/256%256;buckets[x/8*32+y/8].push_back({i,x,y});}for(int q=0;q<32;++q){int x=13*q%256,y=29*q%256;for(int bx=std::max(0,x-12)/8;bx<=std::min(255,x+12)/8;++bx)for(int by=std::max(0,y-12)/8;by<=std::min(255,y+12)/8;++by){auto it=buckets.find(bx*32+by);if(it==buckets.end())continue;for(auto p:it->second){int dx=p.x-x,dy=p.y-y;if(dx*dx+dy*dy<=144)total+=I(p.id)+1;}}}return total;}
 if(w==15){std::vector<std::array<int,2>> a(n);for(int i=0;i<n;++i)a[i]={i%101,0};int delta[]={-1,-3,5};for(int t=0;t<60;++t)for(auto& v:a){if(v[0]<20)v[1]=2;else if(v[0]>=80)v[1]=1;v[0]=std::clamp(v[0]+delta[v[1]],0,100);}for(auto v:a)total+=v[0]+101*v[1];return total;}
 if(w==16){std::vector<std::unordered_map<int,int>> bags(n);I initial=0,after=0;for(int i=0;i<n;++i)for(int k=0;k<16;++k){int v=(i+k)%8;bags[i][k]=v;initial+=v;}for(int r=0;r<32;++r){int k=r%16;for(int i=0;i<n;++i)if(bags[i].at(k)>0){--bags[i].at(k);++bags[(i+1)%n].at(k);}}for(int i=0;i<n;++i)for(auto [k,v]:bags[i]){after+=v;total+=I(v)*(1+i%17)*(1+k);}if(after!=initial)throw std::runtime_error("conservation");return total;}
 throw std::runtime_error("workload");}
int main(int argc,char** argv){try{
 if(argc==2&&std::string(argv[1])=="--version"){std::cout<<"MSVC "<<_MSC_FULL_VER<<'\n';return 0;}
 if(argc!=3&&argc!=5)return 2;
 std::string w=argv[1],s=argv[2];if(w.size()!=3||w[0]!='B'||s.empty()||s.find_first_not_of("0123456789")!=std::string::npos)return 2;
 int b=std::stoi(w.substr(1)),n=std::stoi(s);if(b<9||b>16||w!=(b==9?"B09":"B"+std::to_string(b))||n<1||n>(b==9?24:1000000))return 2;
 if(argc==3){std::cout<<run(b,n)<<'\n';return 0;}
 auto count=[](const std::string& x){if(x.empty()||x.find_first_not_of("0123456789")!=std::string::npos)throw std::runtime_error("repeat count");return std::stoi(x);};
 int warm=count(argv[3]),samples=count(argv[4]);if(warm>10000||samples<1||samples>10000-warm)return 2;
 std::vector<std::pair<I,I>> records;
 for(int i=0;i<warm+samples;++i){auto start=std::chrono::steady_clock::now();I value=run(b,n);auto elapsed=std::chrono::steady_clock::now()-start;records.emplace_back(std::chrono::duration_cast<std::chrono::nanoseconds>(elapsed).count(),value);}
 std::cout<<'[';for(size_t i=0;i<records.size();++i){if(i)std::cout<<',';std::cout<<'['<<records[i].first<<','<<records[i].second<<']';}std::cout<<"]\n";
 }catch(const std::exception& e){std::cerr<<e.what()<<'\n';return 2;}}
