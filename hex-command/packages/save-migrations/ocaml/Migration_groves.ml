(* V53 -> V54: Cut Groves camp inspection switched from 1-turn own clocks to
   immediate ownership; strip retired camp hold clocks on groves-inquiry. *)
open Historical_types

let retired_groves_hold (item : fragments_native_state38_campaign_member1_scripts_member1_holds_item) =
  item.event = {js|inspect-camp-north|js}
  || item.event = {js|inspect-camp-center|js}
  || item.event = {js|inspect-camp-south|js}

let convert_scripts (scripts : save52_member0_checkpoint_state_campaign_member1_scripts) :
    save52_member0_checkpoint_state_campaign_member1_scripts =
  match scripts with
  | `Null -> `Null
  | `Object2 value ->
      `Object2
        {
          value with
          holds =
            Array.of_list
              (List.filter (fun item -> not (retired_groves_hold item)) (Array.to_list value.holds));
        }

let convert_state (state : V53.current_state) : V54.current_state =
  if state.map_id <> {js|groves-inquiry|js} then state
  else
    let campaign =
      match state.campaign with
      | `Null -> `Null
      | `Object2 campaign -> `Object2 { campaign with scripts = convert_scripts campaign.scripts }
    in
    { state with campaign }

let convert_version (_ : literal_53) : literal_54 = `V54

let convert_save (value : save53) : save54 =
  match value with
  | `Current { wire; pending_enemy; undo; progress; version; checkpoint; setup } ->
      `Current
        {
          wire;
          pending_enemy;
          undo;
          progress;
          version = convert_version version;
          checkpoint;
          setup;
        }
  | `Turn { wire; pending_enemy; undo; progress; version; checkpoint; setup } ->
      `Turn
        {
          wire;
          pending_enemy;
          undo;
          progress;
          version = convert_version version;
          checkpoint;
          setup;
        }

let v53 (old : V53.t) : V54.t =
  let convert checkpoint undo =
    Migration_late.convert_state_and_undo_with_codecs
      ~encode_change:Historical_codec.V53.current_changes_item_to_json
      ~decode_change:Historical_codec.V54.current_changes_item_of_json
      ~encode_old:Historical_codec.V53.current_state_to_json
      ~decode_old:Historical_codec.V53.current_state_of_json
      ~encode_new:Historical_codec.V54.current_state_to_json convert_state checkpoint undo
  in
  match (old, convert_save old) with
  | `Current old, `Current value ->
      let state, undo = convert old.checkpoint.state (Some old.undo) in
      `Current { value with checkpoint = { value.checkpoint with state }; undo = Option.get undo }
  | `Turn old, `Turn value ->
      let state, _ = convert old.checkpoint.state None in
      `Turn { value with checkpoint = { value.checkpoint with state } }
  | _ -> assert false
