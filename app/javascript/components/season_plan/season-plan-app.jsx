import { useMemo } from "react";
import { Provider } from "react-redux";
import { createSeasonPlanStore } from "@/season_plan/store";
import i18n from "@/i18n";
import { PlanContext } from "./plan-context";
import SeasonPlanView from "./season-plan-view";

// props arrive as the snake_case JSON of the view
const SeasonPlanApp = ({ season_id: seasonId, locale, store }) => {
  i18n.locale = locale;
  const planStore = useMemo(() => store || createSeasonPlanStore(), [store]);
  const context = useMemo(() => ({ locale }), [locale]);

  return (
    <Provider store={planStore}>
      <PlanContext.Provider value={context}>
        <SeasonPlanView seasonId={seasonId} />
      </PlanContext.Provider>
    </Provider>
  );
};

export default SeasonPlanApp;
