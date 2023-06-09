
var benefit_title = document.querySelector(".description.benefit-title");
var requirement_title = document.querySelector(".requirement-title");
var benefit_text = document.querySelector(".benefit-text");
var requirement_text = document.querySelector(".requirement-text");
benefit_title.addEventListener("click", () => {

    if (benefit_text.classList.contains('show')) {
        benefit_text.classList.remove('show');
    }
    else {
        benefit_text.classList.toggle("show");
    }

});
requirement_title.addEventListener("click", () => {

    if (requirement_text.classList.contains('show')) {
        requirement_text.classList.remove('show');
    }
    else {
        requirement_text.classList.toggle("show");
    }

});
