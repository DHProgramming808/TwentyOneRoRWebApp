// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"
import "channels"

import "./play.js"

import * as ActionCable from "@rails/actioncable"
window.ActionCable = ActionCable