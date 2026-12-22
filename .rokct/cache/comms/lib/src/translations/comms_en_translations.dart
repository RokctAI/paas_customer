// Copyright (c) 2026 ROKCT INTELLIGENCE (PTY) LTD
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU Affero General Public License as published
// by the Free Software Foundation, version 3.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU Affero General Public License for more details.
//
// You should have received a copy of the GNU Affero General Public License
// along with this program. If not, see <https://www.gnu.org/licenses/>.


// Bundled English (en) UI strings for the translation keys this SDK uses.
// Keys are BACKEND translation keys (the values TrKeys constants hold).
// Served backend rows always win; this map is the offline/unseeded fallback
// consulted by base_sdk's BundledTranslations before the humanized key.
const Map<String, String> kCommsEnTranslations = {
  'new_notifications': 'New notifications',
  'you_have_unseen_notifications': 'You have notifications you haven\'t seen',
  // The Markdown viewer and the PDF card (presentation/viewers/).
  'markdown_copied': 'Copied',
  'pdf_x_pages': 'PDF · {0} pages',
  'pdf_open': 'Open',
  // Blind mode (presentation/blind/).
  'blind_answered': 'Answered: {0}. Working on it.',
  'blind_ask': '{0} asks: {1} Say one of: {2}. Or say what to do instead. Press volume down to answer.',
  'blind_ask_big': '{0} asks',
  'blind_ask_helper': '{0} asks: {1} This needs someone to help you on the screen.',
  'blind_asleep': 'Sleeping.',
  'blind_asleep_hint': 'Tap the screen or press a volume key to wake me. A reply wakes me too.',
  'blind_cancelled': 'Cancelled.',
  'blind_heard_nothing': 'I did not hear anything. Press volume down to try again.',
  'blind_k_add': 'Add something more',
  'blind_k_again': 'Say it again',
  'blind_k_answer': 'Answer out loud',
  'blind_k_cancel': 'Cancel and start again',
  'blind_k_hear_last': 'Hear the last reply again',
  'blind_k_send': 'Send (two buzzes)',
  'blind_k_start': 'Start talking',
  'blind_k_stop_answer': 'Stop and answer',
  'blind_k_wake_hear': 'Wake up and hear the last reply',
  'blind_k_wake_talk': 'Wake up and start talking',
  'blind_leave_hold': 'Keep holding to leave blind mode.',
  'blind_left': 'Blind mode is off.',
  'blind_listening': 'Listening…',
  'blind_listening_sub': 'Speak now. Press volume up to send.',
  'blind_mode': 'Blind mode',
  'blind_no_mic': 'I can not hear on this phone. Ask someone to allow the microphone for {0}.',
  'blind_no_reply_yet': 'No reply yet.',
  'blind_problem': 'Something went wrong. Press volume down to try again.',
  'blind_ready': 'Press volume down to talk.',
  'blind_ready_sub': 'One buzz means I am listening.',
  'blind_reply': 'Reply',
  'blind_sent': 'Sent. Working on it.',
  'blind_sent_sub': 'The answer is spoken as soon as it comes.',
  'blind_state_ask': 'ASKS YOU',
  'blind_state_asleep': 'Asleep',
  'blind_state_listening': 'LISTENING  {0}',
  'blind_state_problem': 'Problem',
  'blind_state_ready': 'Ready',
  'blind_state_sent': 'Sent',
  'blind_state_speaking': 'SPEAKING',
  'blind_vol_down': 'Vol −',
  'blind_vol_up': 'Vol +',
  'blind_welcome': 'Blind mode. You are talking to {0}. Press volume down to talk. Hold both volume keys for three seconds to leave blind mode.',
  // One press (presentation/blind/one_press.dart). In one_press_intro {0} is who
  // the person talks to and {1} the app; in one_press_done and _sub {0} is who;
  // in one_press_skipped {0} is where in the app; in the rest {0} is the app.
  'one_press_ask_someone': 'Your phone did not open its settings. Ask someone to open Settings, then Apps, then Default apps, then Digital assistant app, and choose {0}.',
  'one_press_big': 'One more step: one press',
  'one_press_done': 'One press is set up. From any app, press and hold your assistant button to talk to {0}.',
  'one_press_failed': 'Your phone did not open its settings. Open Settings, then Apps, then Default apps, then Digital assistant app.',
  'one_press_intro': 'Blind mode is on for {0}. One more step: set up one press, so holding your phone\'s assistant button brings up {0} from any app. Press volume down or tap the screen, and I will open your phone\'s assistant settings. There, choose Digital assistant app, then choose {1}, then go back to {1}. Press volume up to hear this again. Hold both volume keys for three seconds to skip.',
  'one_press_k_skip': 'Hold both for three seconds to skip',
  'one_press_not_now': 'Not now',
  'one_press_not_yet': '{0} is not your assistant app yet. Press volume down to open the settings again, or hold both volume keys for three seconds to skip.',
  'one_press_open': 'Open assistant settings',
  'one_press_opening': 'Opening your assistant settings. Choose Digital assistant app, then choose {0}, then go back to {0}.',
  'one_press_skip_hold': 'Keep holding to skip one press.',
  'one_press_skipped': 'Skipped. You can set up one press later in {0}.',
  'one_press_state': 'One press',
  'one_press_step1': 'Open your phone\'s digital assistant settings',
  'one_press_step2': 'Choose {0} as your digital assistant app',
  'one_press_step3': 'Come back to {0}',
  'one_press_sub': 'Hold your phone\'s assistant button in any app to talk to {0}.',
};
