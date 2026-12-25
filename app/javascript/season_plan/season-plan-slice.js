import { createAsyncThunk, createSlice } from "@reduxjs/toolkit";
import axios from "axios";
import { freeSeatsOfSession, seatOfMember } from "./selectors";

const csrfToken = () =>
  document.querySelector("meta[name='csrf-token']")?.content;

export const loadPlan = createAsyncThunk(
  "seasonPlan/loadPlan",
  async (seasonId) => {
    const { data } = await axios.get(`/v1/seasons/${seasonId}.json`);
    return data;
  },
);

// teamMemberId null frees the seat
export const assignSeat = createAsyncThunk(
  "seasonPlan/assignSeat",
  async ({ seatId, teamMemberId }) => {
    const { data } = await axios.patch(
      `/v1/training_seats/${seatId}.json`,
      { training_seat: { team_member_id: teamMemberId } },
      { headers: { "X-CSRF-Token": csrfToken() } },
    );
    window.dispatchEvent(new CustomEvent("season-plan:changed"));
    return data.seat;
  },
);

// A member without a seat takes a free one, a member with a seat gives it up.
export const toggleSeat =
  ({ sessionId, memberId }) =>
  (dispatch, getState) => {
    const { seats } = getState().seasonPlan;
    const own = seatOfMember(seats, sessionId, memberId);
    const seat = own || freeSeatsOfSession(seats, sessionId)[0];
    if (!seat) return undefined;

    return dispatch(
      assignSeat({ seatId: seat.id, teamMemberId: own ? null : memberId }),
    );
  };

const initialState = {
  status: "loading",
  saveFailed: false,
  season: null,
  trainingSessions: [],
  members: [],
  seats: [],
  policies: { seats: { update: false } },
};

const seasonPlanSlice = createSlice({
  name: "seasonPlan",
  initialState,
  reducers: {},
  extraReducers: (builder) => {
    builder
      .addCase(loadPlan.pending, (state) => {
        state.status = "loading";
      })
      .addCase(loadPlan.fulfilled, (state, { payload }) => {
        state.status = "ready";
        state.season = payload.season;
        state.trainingSessions = payload.training_sessions;
        state.members = payload.members;
        state.seats = payload.seats;
        state.policies = payload.policies;
      })
      .addCase(loadPlan.rejected, (state) => {
        state.status = "error";
      })
      .addCase(assignSeat.pending, (state) => {
        state.saveFailed = false;
      })
      .addCase(assignSeat.fulfilled, (state, { payload }) => {
        const index = state.seats.findIndex((seat) => seat.id === payload.id);
        state.seats[index] = payload;
      })
      .addCase(assignSeat.rejected, (state) => {
        state.saveFailed = true;
      });
  },
});

export default seasonPlanSlice.reducer;
