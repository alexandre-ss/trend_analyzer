pin "application", preload: true
pin "@hotwired/turbo-rails", to: "turbo.es2017.esm.js"
pin "@hotwired/stimulus", to: "stimulus.esm.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin "action_cable", to: "actioncable.esm.js"
pin "actioncable", to: "actioncable.esm.js"
pin_all_from "app/javascript/controllers", under: "controllers"
