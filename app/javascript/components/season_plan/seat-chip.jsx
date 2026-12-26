import { CheckIcon } from "lucide-react";

// A free seat chip stands for all free seats of a training and shows their count.
export const FreeSeatsChip = ({ count }) => (
  <div className="qa-free-seat flex h-[22px] w-[22px] items-center justify-center rounded-sm border border-dashed border-lt-clay bg-lt-clay-05 text-xs font-bold text-lt-clay-dark">
    {count}
  </div>
);

// For admins a seat given by hand is dark and a seat planned by the optimizer is light. Everybody else is not
// told the difference (pinned is missing) and sees every seat dark.
export const SeatChip = ({ pinned }) => (
  <div
    className={`qa-seat flex h-[22px] w-[22px] items-center justify-center rounded-sm ${pinned === false ? "bg-lt-green-20 text-lt-green-dark" : "bg-lt-green text-lt-white"} ${pinned ? "qa-seat-pinned" : ""}`}
  >
    <CheckIcon size={14} />
  </div>
);
