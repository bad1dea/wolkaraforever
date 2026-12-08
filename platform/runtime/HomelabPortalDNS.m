// Homelab private-server redirect (WoW Forever). The guest resolves the
// Battle.net portal host; we resolve our DDNS name (-> our dynamic WAN) in its
// place, fresh every call, so it follows the IP and works off-LAN. iPhone-safe:
// no hosts file. Compiled into the Tolkara app (project.yml AppBase sources:
// runtime), so it also catches the guest's in-process libc getaddrinfo.
#include <stdlib.h>
#include <string.h>
#include <netdb.h>
#include <stdio.h>
#define HL_PORTAL "trinity.actual.battle.net"
static const char *hl_target(void){ const char*e=getenv("FOREVER_PORTAL_TARGET"); return (e&&*e)?e:"bypass.khuong.ca"; }
static int hl_getaddrinfo(const char*node,const char*service,const struct addrinfo*hints,struct addrinfo**res){
  const char*use=node;
  if(node){
    size_t n=strlen(node); const char*suf=".actual.battle.net"; size_t sl=strlen(suf);
    if(strcasecmp(node,HL_PORTAL)==0 || (n>sl && strcasecmp(node+n-sl,suf)==0)){
      use=hl_target();
      fprintf(stderr,"[homelab] portal %s -> %s\n",node,use);
    }
  }
  return getaddrinfo(use,service,hints,res);
}
__attribute__((used)) static struct { const void*repl; const void*orig; }
_hl_interpose_gai __attribute__((section("__DATA,__interpose"))) =
  { (const void*)(unsigned long)&hl_getaddrinfo, (const void*)(unsigned long)&getaddrinfo };
