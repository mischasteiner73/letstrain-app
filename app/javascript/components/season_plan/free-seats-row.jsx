import i18n from "@/i18n";
import { useSelector } from "react-redux";
import { freeSeatsOfSession } from "@/season_plan/selectors";
import { FreeSeatsChip } from "./seat-chip";

const FreeSeatsCell = ({ session }) => {
  const seats = useSelector((state) => state.seasonPlan.seats);
  const count = freeSeatsOfSession(seats, session.id).length;

  return (
    <div
      className={`qa-free-seats-cell-${session.id} flex min-h-[34px] items-center justify-center border-b border-l border-lt-gray-20 bg-lt-gray-05 p-1`}
    >
      {count > 0 && <FreeSeatsChip count={count} />}
    </div>
  );
};

const FreeSeatsRow = ({ sessions }) => {
  return (
    <>
      <div className="qa-free-seats-row lt-plan-name-cell bg-lt-gray-05 font-bold">
        {i18n.t("frontend.season_plan.free_seats")}
      </div>
      <div className="border-b border-lt-gray-20 bg-lt-gray-05" />
      {sessions.map((session) => (
        <FreeSeatsCell key={session.id} session={session} />
      ))}
    </>
  );
};

export default FreeSeatsRow;
