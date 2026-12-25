import { CheckIcon } from "lucide-react";

// A free seat chip stands for all free seats of a training and shows their count.
export const FreeSeatsChip = ({ count }) => (
  <div className="qa-free-seat flex h-[22px] w-[22px] items-center justify-center rounded-sm border border-dashed border-lt-clay bg-lt-clay-05 text-xs font-bold text-lt-clay-dark">
    {count}
  </div>
);

// A seat given by hand is dark, a seat planned by the optimizer is light.
export const SeatChip = ({ pinned }) => (
  <div
    className={`qa-seat flex h-[22px] w-[22px] items-center justify-center rounded-sm ${pinned ? "qa-seat-pinned bg-lt-green text-lt-white" : "bg-lt-green-20 text-lt-green-dark"}`}
  >
    <CheckIcon size={14} />
  </div>
);
