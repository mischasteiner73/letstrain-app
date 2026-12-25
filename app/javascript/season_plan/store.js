import { configureStore } from "@reduxjs/toolkit";
import seasonPlanReducer from "./season-plan-slice";

export const createSeasonPlanStore = () =>
  configureStore({ reducer: { seasonPlan: seasonPlanReducer } });
