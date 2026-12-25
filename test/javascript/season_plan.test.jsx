import { act } from "react";
import { render, screen, within } from "@testing-library/react";
import axios from "axios";
import SeasonPlanApp from "@/components/season_plan/season-plan-app";
import { createSeasonPlanStore } from "@/season_plan/store";
import {
  assignSeat,
  loadPlan,
  toggleSeat,
} from "@/season_plan/season-plan-slice";

vi.mock("axios");

const plan = ({ update = true } = {}) => ({
  season: {
    id: 1,
    name: "Winter",
    starts_on: "2026-10-01",
    ends_on: "2027-03-31",
  },
  training_sessions: [
    { id: 10, date: "2026-10-06", time: "18:00", participants: 2 },
    { id: 11, date: "2026-10-13", time: "18:00", participants: 2 },
  ],
  members: [
    {
      id: 100,
      full_name: "Anna Muster",
      play: "100 %",
      absences: [{ starts_on: "2026-10-13", ends_on: "2026-10-20" }],
    },
    {
      id: 101,
      full_name: "Boris Keller",
      play: "50 %",
      expected_trainings: { min: 5, max: 6 },
      absences: [],
    },
  ],
  seats: [
    { id: 1, training_session_id: 10, team_member_id: 100 },
    { id: 2, training_session_id: 10, team_member_id: null },
    { id: 3, training_session_id: 11, team_member_id: null },
    { id: 4, training_session_id: 11, team_member_id: null },
  ],
  policies: { seats: { update } },
});

const renderPlan = async (data = plan()) => {
  axios.get.mockResolvedValue({ data });
  const store = createSeasonPlanStore();
  await act(async () => {
    render(<SeasonPlanApp season_id={1} locale="de" store={store} />);
  });
  return store;
};

const cell = (container, memberId, sessionId) =>
  container.querySelector(`.qa-cell-${memberId}-${sessionId}`);

describe("season plan", () => {
  afterEach(() => {
    vi.resetAllMocks();
  });

  it("shows free seats per training and the filled count in the header", async () => {
    await renderPlan();
    const container = document.body;

    expect(
      container.querySelector(".qa-free-seats-cell-10 .qa-free-seat"),
    ).toHaveTextContent("1");
    expect(
      container.querySelector(".qa-free-seats-cell-11 .qa-free-seat"),
    ).toHaveTextContent("2");
    expect(
      within(container.querySelector(".qa-session-header-10")).getByText("1/2"),
    ).toBeInTheDocument();
    expect(screen.getByText("Freie Plätze")).toBeInTheDocument();
  });

  it("shows the seat of a member, the absence icon and the member total", async () => {
    await renderPlan();
    const container = document.body;

    expect(cell(container, 100, 10).querySelector(".qa-seat")).not.toBeNull();
    expect(cell(container, 100, 11).querySelector(".qa-absent")).not.toBeNull();
    expect(cell(container, 101, 11).querySelector(".qa-absent")).toBeNull();
    expect(container.querySelector(".qa-member-total-100")).toHaveTextContent(
      "1",
    );
  });

  it("shows the expected trainings in brackets for a percentage member", async () => {
    await renderPlan();
    const container = document.body;

    expect(container.querySelector(".qa-member-row-101")).toHaveTextContent(
      "50 % (5–6)",
    );
    expect(container.querySelector(".qa-member-row-100")).not.toHaveTextContent(
      "(",
    );
  });

  it("shows a hint when the season has no trainings", async () => {
    await renderPlan({ ...plan(), training_sessions: [], seats: [] });

    expect(
      screen.getByText("Für diese Saison gibt es noch keine Trainings."),
    ).toBeInTheDocument();
  });

  it("shows an error when the plan cannot be loaded", async () => {
    axios.get.mockRejectedValue(new Error("boom"));
    await act(async () => {
      render(
        <SeasonPlanApp
          season_id={1}
          locale="de"

          store={createSeasonPlanStore()}
        />,
      );
    });

    expect(
      screen.getByText("Der Plan konnte nicht geladen werden."),
    ).toBeInTheDocument();
  });
});

describe("season plan store", () => {
  it("takes a free seat for a member and frees it on the second toggle", async () => {
    const store = await loadedStore();
    axios.patch.mockResolvedValueOnce({
      data: { seat: { id: 2, training_session_id: 10, team_member_id: 101 } },
    });
    await store.dispatch(toggleSeat({ sessionId: 10, memberId: 101 }));

    expect(axios.patch).toHaveBeenLastCalledWith(
      "/v1/training_seats/2.json",
      { training_seat: { team_member_id: 101 } },
      expect.anything(),
    );

    axios.patch.mockResolvedValueOnce({
      data: { seat: { id: 2, training_session_id: 10, team_member_id: null } },
    });
    await store.dispatch(toggleSeat({ sessionId: 10, memberId: 101 }));

    expect(axios.patch).toHaveBeenLastCalledWith(
      "/v1/training_seats/2.json",
      { training_seat: { team_member_id: null } },
      expect.anything(),
    );
  });

  afterEach(() => {
    vi.resetAllMocks();
  });

  const loadedStore = async () => {
    axios.get.mockResolvedValue({ data: plan() });
    const store = createSeasonPlanStore();
    await store.dispatch(loadPlan(1));
    return store;
  };

  it("replaces the seat with the server answer when assigning", async () => {
    const store = await loadedStore();
    axios.patch.mockResolvedValue({
      data: { seat: { id: 2, training_session_id: 10, team_member_id: 101 } },
    });

    await store.dispatch(assignSeat({ seatId: 2, teamMemberId: 101 }));

    expect(axios.patch).toHaveBeenCalledWith(
      "/v1/training_seats/2.json",
      { training_seat: { team_member_id: 101 } },
      expect.anything(),
    );
    expect(store.getState().seasonPlan.seats[1].team_member_id).toBe(101);
  });

  it("keeps the seat and flags the failure when the server rejects", async () => {
    const store = await loadedStore();
    axios.patch.mockRejectedValue(new Error("422"));

    await store.dispatch(assignSeat({ seatId: 2, teamMemberId: 100 }));

    expect(store.getState().seasonPlan.seats[1].team_member_id).toBeNull();
    expect(store.getState().seasonPlan.saveFailed).toBe(true);
  });
});
