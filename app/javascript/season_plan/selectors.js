export const seatsOfSession = (seats, sessionId) =>
  seats.filter((seat) => seat.training_session_id === sessionId);

export const freeSeatsOfSession = (seats, sessionId) =>
  seatsOfSession(seats, sessionId).filter((seat) => !seat.team_member_id);

export const seatOfMember = (seats, sessionId, memberId) =>
  seats.find(
    (seat) =>
      seat.training_session_id === sessionId &&
      seat.team_member_id === memberId,
  );

export const assignedCount = (seats, sessionId) =>
  seatsOfSession(seats, sessionId).filter((seat) => seat.team_member_id).length;

export const memberSeatCount = (seats, memberId) =>
  seats.filter((seat) => seat.team_member_id === memberId).length;

// ISO date strings compare correctly as plain strings
export const isAbsent = (member, date) =>
  member.absences.some(
    (absence) => absence.starts_on <= date && date <= absence.ends_on,
  );
