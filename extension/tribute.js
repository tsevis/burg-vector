/* The tribute to Kai Krause, opened from the balloon logo, as in Burg Theater.
   A click or Esc closes it; the signature opens tsevis.com in the default browser. */
(() => {
  "use strict";
  const SITE="https://tsevis.com";
  const $=id=>document.getElementById(id);
  const page=$("tribute"), logo=$("logo"), signature=$("signature");
  let returnFocus=null;

  const open=()=>{
    returnFocus=document.activeElement;
    page.hidden=false;
    page.focus();
  };
  const close=()=>{
    if (page.hidden) return;
    page.hidden=true;
    (returnFocus && returnFocus.isConnected ? returnFocus : logo).focus();
  };
  const visit=()=>{
    const util=window.cep && window.cep.util;
    if (util && typeof util.openURLInDefaultBrowser==="function") util.openURLInDefaultBrowser(SITE);
    else window.open(SITE,"_blank","noopener");
  };

  logo.addEventListener("click",open);
  page.addEventListener("click",close);
  page.addEventListener("keydown",e=>{if (e.key==="Escape") {e.preventDefault();close();}});
  signature.addEventListener("click",e=>{e.preventDefault();e.stopPropagation();visit();});
})();
