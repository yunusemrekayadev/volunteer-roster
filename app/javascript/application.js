import "@hotwired/turbo-rails";
import { Application } from "@hotwired/stimulus";
import BoardController from "controllers/board_controller";

const application = Application.start();
application.register("board", BoardController);
