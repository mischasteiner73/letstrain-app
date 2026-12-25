import { useSelector } from "react-redux";
import { format, parseISO } from "date-fns";
import { assignedCount } from "@/season_plan/selectors";
import { usePlanContext } from "./plan-context";

const SessionHeader = ({ session }) => {
  const { locale } = usePlanContext();
  const assigned = useSelector((state) =>
    assignedCount(state.seasonPlan.seats, session.id),
  );
  const date = parseISO(session.date);
  const weekday = new Intl.DateTimeFormat(locale, { weekday: "short" }).format(
    date,
  );
  const full = assigned === session.participants;

  return (
    <div
      className={`qa-session-header-${session.id} flex flex-col items-center border-b border-l border-lt-gray-20 px-1 pb-1 text-center text-xs`}
    >
      <span className="font-bold">
        {weekday} {format(date, "dd.MM.")}
      </span>
      <span className="text-lt-gray">{session.time}</span>
      <span
        className={`qa-session-count mt-1 rounded-full px-2 ${full ? "bg-lt-green-20 text-lt-green-dark" : "bg-lt-clay-20 text-lt-clay-dark"}`}
      >
        {assigned}/{session.participants}
      </span>
    </div>
  );
};

export default SessionHeader;
