document.addEventListener("DOMContentLoaded", () => {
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
});
function handleKeyPress(event) {

    console.log("A key was pressed! Key: " + event.key);
}

var inputField = document.querySelector("#user-input");

inputField.addEventListener("input", (event) => {
    var userInput = event.target.value;
    console.log("Kí tự người dùng gõ: " + userInput);
});