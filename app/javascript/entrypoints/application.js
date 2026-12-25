import "@hotwired/turbo-rails";
import { Application } from "@hotwired/stimulus";
import DrawerController from "../controllers/drawer_controller";
import DropdownController from "../controllers/dropdown_controller";
import PlayModeController from "../controllers/play_mode_controller";
import TomSelectController from "../controllers/tom_select_controller";
import TrainingTimeController from "../controllers/training_time_controller";
import { mountReact } from "../helper/mount_react";
import SeasonPlanApp from "../components/season_plan/season-plan-app";
import { createIcons, icons } from "lucide";

const application = Application.start();
window.Stimulus = application;
application.register("drawer", DrawerController);
application.register("dropdown", DropdownController);
application.register("play-mode", PlayModeController);
application.register("tom-select", TomSelectController);
application.register("training-time", TrainingTimeController);

const renderIcons = () => createIcons({ icons });
document.addEventListener("turbo:load", renderIcons);

const reactComponents = { SeasonPlan: SeasonPlanApp };
document.addEventListener("turbo:load", () => mountReact(reactComponents));
