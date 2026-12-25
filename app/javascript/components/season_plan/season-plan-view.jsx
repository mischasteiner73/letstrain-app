import i18n from "@/i18n";
import { useEffect } from "react";
import { useDispatch, useSelector } from "react-redux";
import { loadPlan } from "@/season_plan/season-plan-slice";
import SessionHeader from "./session-header";
import FreeSeatsRow from "./free-seats-row";
import MemberRow from "./member-row";

const NAMES_COLUMN = "minmax(150px, 220px)";
const SESSION_COLUMN = "70px";
const TOTAL_COLUMN = "48px";

const SeasonPlanView = ({ seasonId }) => {
  const dispatch = useDispatch();
  const { status, saveFailed, trainingSessions, members } = useSelector(
    (state) => state.seasonPlan,
  );

  useEffect(() => {
    dispatch(loadPlan(seasonId));
  }, [dispatch, seasonId]);

  if (status === "loading") return <div className="qa-plan-loading" />;
  if (status === "error") {
    return (
      <p className="qa-plan-load-error text-lt-red">
        {i18n.t("frontend.season_plan.load_error")}
      </p>
    );
  }
  if (trainingSessions.length === 0) {
    return (
      <p className="qa-plan-empty">
        {i18n.t("frontend.season_plan.no_trainings")}
      </p>
    );
  }

  const columns = `${NAMES_COLUMN} ${TOTAL_COLUMN} repeat(${trainingSessions.length}, ${SESSION_COLUMN})`;

  return (
    <div>
      {saveFailed && (
        <p className="qa-save-error lt-form-error-notification">
          {i18n.t("frontend.season_plan.save_error")}
        </p>
      )}
      <div className="qa-plan-grid overflow-x-auto pb-2">
        <div
          className="mx-auto grid w-fit"
          style={{ gridTemplateColumns: columns }}
        >
          <div className="lt-plan-name-cell font-bold">
            {i18n.t("frontend.season_plan.trainings")}
          </div>
          <div />
          {trainingSessions.map((session) => (
            <SessionHeader key={session.id} session={session} />
          ))}

          <FreeSeatsRow sessions={trainingSessions} />

          {members.map((member) => (
            <MemberRow
              key={member.id}
              member={member}
              sessions={trainingSessions}
            />
          ))}
        </div>
      </div>
    </div>
  );
};

export default SeasonPlanView;
