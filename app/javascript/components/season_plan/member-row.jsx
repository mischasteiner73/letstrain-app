import i18n from "@/i18n";
import { useDispatch, useSelector } from "react-redux";
import { CalendarOffIcon } from "lucide-react";
import { toggleSeat } from "@/season_plan/season-plan-slice";
import {
  freeSeatsOfSession,
  isAbsent,
  memberSeatCount,
  seatOfMember,
} from "@/season_plan/selectors";
import { SeatChip } from "./seat-chip";

const MemberCell = ({ member, session }) => {
  const dispatch = useDispatch();
  const { seats, policies } = useSelector((state) => state.seasonPlan);
  const seat = seatOfMember(seats, session.id, member.id);
  const absent = isAbsent(member, session.date);
  const canToggle =
    policies.seats.update &&
    (seat || freeSeatsOfSession(seats, session.id).length > 0);

  return (
    <div
      role={policies.seats.update ? "button" : undefined}
      onClick={() =>
        canToggle &&
        dispatch(toggleSeat({ sessionId: session.id, memberId: member.id }))
      }
      className={`qa-cell-${member.id}-${session.id} relative flex min-h-[34px] items-center justify-center border-b border-l border-lt-gray-10 ${canToggle ? "cursor-pointer hover:bg-lt-green-20" : ""}`}
    >
      {absent && (
        <span
          className="qa-absent absolute top-0.5 right-1 text-lt-clay"
          title={i18n.t("frontend.season_plan.absent")}
        >
          <CalendarOffIcon size={14} />
        </span>
      )}
      {seat && <SeatChip pinned={seat.pinned} />}
    </div>
  );
};

const formatRange = ({ min, max }) => (min === max ? min : `${min}–${max}`);

const MemberRow = ({ member, sessions }) => {
  const total = useSelector((state) =>
    memberSeatCount(state.seasonPlan.seats, member.id),
  );

  return (
    <>
      <div
        className={`qa-member-row-${member.id} lt-plan-name-cell flex flex-col justify-center border-b border-lt-gray-10`}
      >
        <span>{member.full_name}</span>
        <span className="qa-member-play text-xs text-lt-gray">
          {member.play}
          {member.expected_trainings &&
            ` (${formatRange(member.expected_trainings)})`}
        </span>
      </div>
      <div
        className={`qa-member-total-${member.id} flex items-center justify-center border-b border-lt-gray-10 font-bold`}
      >
        {total}
      </div>
      {sessions.map((session) => (
        <MemberCell key={session.id} member={member} session={session} />
      ))}
    </>
  );
};

export default MemberRow;
