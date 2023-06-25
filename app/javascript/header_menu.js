var headerBlock=document.getElementById('head_block')
var mobileMenu=document.getElementById('btn-menu')
mobileMenu.addEventListener('click' ,function(){
    var isClosed=headerBlock.style.display==='block'
    if (isClosed) {
        headerBlock.style.display='none'
    } else {
        headerBlock.style.display='block'
    }
})