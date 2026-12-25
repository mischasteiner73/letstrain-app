import { createContext, useContext } from "react";

export const PlanContext = createContext({ locale: "de" });

export const usePlanContext = () => useContext(PlanContext);
