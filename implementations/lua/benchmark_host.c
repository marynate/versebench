#include <windows.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <lua.h>
#include <lauxlib.h>
#include <lualib.h>

int main(int argc,char **argv) {
    if(argc!=7) return 2;
    int n=atoi(argv[3]), warmups=atoi(argv[4]), samples=atoi(argv[5]);
    if(n<1 || warmups<0 || samples<1 || warmups+samples>10000) return 2;
    LARGE_INTEGER freq,a,b;
    if(!QueryPerformanceFrequency(&freq)) return 2;
    lua_State *L=luaL_newstate(); if(!L) return 2;
    luaL_openlibs(L);
    if(strcmp(argv[6],"off")==0 && luaL_dostring(L,"jit.off(); jit.flush()")) goto fail;
    lua_pushboolean(L,1); lua_setglobal(L,"BENCH_EMBEDDED");
    if(luaL_loadfile(L,argv[1]) || lua_pcall(L,0,1,0)) goto fail;
    if(!lua_isfunction(L,-1)) {lua_close(L);return 2;}
    printf("[");
    for(int i=0;i<warmups+samples;i++) {
        lua_pushvalue(L,1); lua_pushstring(L,argv[2]); lua_pushinteger(L,n);
        QueryPerformanceCounter(&a);
        if(lua_pcall(L,2,1,0)) goto fail;
        QueryPerformanceCounter(&b);
        if(lua_type(L,-1)!=LUA_TNUMBER) {lua_close(L);return 2;}
        printf("%s[%.0f,%.17g]",i?",":"",(double)(b.QuadPart-a.QuadPart)*1e9/(double)freq.QuadPart,(double)lua_tonumber(L,-1));
        lua_pop(L,1);
    }
    puts("]");lua_close(L);return 0;
fail:
    fprintf(stderr,"%s\n",lua_tostring(L,-1));lua_close(L);return 1;
}
