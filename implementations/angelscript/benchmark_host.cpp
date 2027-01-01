#include <windows.h>
#include <psapi.h>
#include <angelscript.h>
#include <scriptarray/scriptarray.h>
#include <scriptstdstring/scriptstdstring.h>
#include <scriptdictionary/scriptdictionary.h>
#include <fstream>
#include <iostream>
#include <iomanip>
#include <sstream>
#include <stdexcept>
#include <vector>
#include <memory>
#include <cmath>

static long long ticks(){ LARGE_INTEGER t; if(!QueryPerformanceCounter(&t)) throw std::runtime_error("QPC"); return t.QuadPart; }
static double ns(long long delta){ LARGE_INTEGER f; if(!QueryPerformanceFrequency(&f)) throw std::runtime_error("QPF"); return double(delta)*1e9/double(f.QuadPart); }
static void check(int r){ if(r<0) throw std::runtime_error("AngelScript API error "+std::to_string(r)); }
static void message(const asSMessageInfo* m,void*){ std::cerr<<m->section<<':'<<m->row<<':'<<m->col<<' '<<m->message<<'\n'; }
static void print(const std::string& s){ std::cerr<<s; }
static CScriptArray* args(){ throw std::runtime_error("CLI entry must not execute in benchmark host"); }
struct GC { asUINT size,destroyed,detected,fresh,newDestroyed; };
static GC gc(asIScriptEngine* e){ GC g{}; e->GetGCStatistics(&g.size,&g.destroyed,&g.detected,&g.fresh,&g.newDestroyed); return g; }
static void emitGC(GC g){ std::cout<<"{\"size\":"<<g.size<<",\"destroyed\":"<<g.destroyed<<",\"detected\":"<<g.detected<<",\"new_objects\":"<<g.fresh<<",\"new_destroyed\":"<<g.newDestroyed<<'}'; }
struct Sample { double elapsed,value; };
int main(int argc,char** argv){
    try {
        if(argc!=6) throw std::runtime_error("usage: host script workload n warmups samples");
        std::string id=argv[2]; int n=std::stoi(argv[3]), warmups=std::stoi(argv[4]), samples=std::stoi(argv[5]);
        bool validId=id.size()==3 && id[0]=='B' && ((id[1]=='0' && id[2]>='1' && id[2]<='9') || (id[1]=='1' && id[2]>='0' && id[2]<='6'));
        if(!validId || n<1 || n>1000000 || (id=="B08" && n<3) || (id=="B09" && n>24) || warmups<0 || warmups>10000 || samples<1 || samples>10000) throw std::runtime_error("invalid arguments");
        std::ifstream file(argv[1],std::ios::binary); if(!file) throw std::runtime_error("script open failed"); std::ostringstream buf; buf<<file.rdbuf(); std::string source=buf.str();
        auto init=ticks();
        auto engine=std::unique_ptr<asIScriptEngine,void(*)(asIScriptEngine*)>(asCreateScriptEngine(),[](asIScriptEngine* p){if(p)p->ShutDownAndRelease();});
        if(!engine) throw std::runtime_error("engine creation failed"); auto* e=engine.get();
        check(e->SetMessageCallback(asFUNCTION(message),nullptr,asCALL_CDECL));
        RegisterStdString(e); RegisterScriptArray(e,false); RegisterStdStringUtils(e); RegisterScriptDictionary(e);
        check(e->RegisterGlobalFunction("void print(const string &in)",asFUNCTION(print),asCALL_CDECL));
        check(e->RegisterGlobalFunction("array<string>@ getCommandLineArgs()",asFUNCTION(args),asCALL_CDECL));
        double init_ns=ns(ticks()-init);
        auto* m=e->GetModule("bench",asGM_ALWAYS_CREATE); auto start=ticks(); check(m->AddScriptSection("kernel",source.data(),source.size())); check(m->Build()); double compile_ns=ns(ticks()-start);
        bool path=id=="B07"; auto* fn=m->GetFunctionByDecl(path?"int pathfinding(bool)":"double run(const string &in, int)"); if(!fn) throw std::runtime_error("missing workload entry");
        auto ctx=std::unique_ptr<asIScriptContext,void(*)(asIScriptContext*)>(e->CreateContext(),[](asIScriptContext* p){if(p)p->Release();}); if(!ctx) throw std::runtime_error("context creation failed");
        auto execute=[&](){ check(ctx->Prepare(fn)); if(path) check(ctx->SetArgByte(0,0)); else {check(ctx->SetArgObject(0,&id));check(ctx->SetArgDWord(1,n));} auto t=ticks(); int r=ctx->Execute(); auto end=ticks(); if(r!=asEXECUTION_FINISHED) throw std::runtime_error("script execution failed: "+std::to_string(r)); double value=path?double(int(ctx->GetReturnDWord())):ctx->GetReturnDouble(); if(!std::isfinite(value)) throw std::runtime_error("nonfinite checksum"); return Sample{ns(end-t),value}; };
        GC before=gc(e); auto first=execute(); std::vector<Sample> warm; for(int i=0;i<warmups;i++){auto s=execute(); if(s.value!=first.value) throw std::runtime_error("warmup checksum mismatch"); warm.push_back(s);} GC pre=gc(e);
        std::vector<Sample> results; results.reserve(samples); for(int i=0;i<samples;i++){auto s=execute(); if(s.value!=first.value) throw std::runtime_error("sample checksum mismatch"); results.push_back(s);} GC after=gc(e);
        PROCESS_MEMORY_COUNTERS pm{}; if(!GetProcessMemoryInfo(GetCurrentProcess(),&pm,sizeof(pm))) throw std::runtime_error("memory query failed");
        std::cout<<std::setprecision(17)<<"{\"version\":\""<<asGetLibraryVersion()<<"\",\"workload\":\""<<id<<"\",\"init_ns\":"<<init_ns<<",\"compile_ns\":"<<compile_ns<<",\"first\":["<<first.elapsed<<','<<first.value<<"],\"samples\":[";
        for(size_t i=0;i<results.size();i++){if(i)std::cout<<',';std::cout<<'['<<results[i].elapsed<<','<<results[i].value<<']';}
        std::cout<<"],\"warmups\":[";for(size_t i=0;i<warm.size();i++){if(i)std::cout<<',';std::cout<<'['<<warm[i].elapsed<<','<<warm[i].value<<']';}
        std::cout<<"],\"peak_working_set_bytes\":"<<pm.PeakWorkingSetSize<<",\"gc_before\":";emitGC(before);std::cout<<",\"gc_pre_samples\":";emitGC(pre);std::cout<<",\"gc_after\":";emitGC(after);std::cout<<"}\n"; return 0;
    } catch(const std::exception& e){std::cerr<<e.what()<<'\n';return 1;}
}
