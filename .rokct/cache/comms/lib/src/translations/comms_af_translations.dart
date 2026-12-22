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


// Bundled Afrikaans (af) UI strings for the translation keys this SDK uses.
// Keys are BACKEND translation keys (the values TrKeys constants hold).
// Served backend rows always win; this map is the offline/unseeded fallback
// consulted by base_sdk's BundledTranslations before the humanized key.
const Map<String, String> kCommsAfTranslations = {
  'new_notifications': 'Nuwe kennisgewings',
  'you_have_unseen_notifications': 'Jy het kennisgewings wat jy nog nie gesien het nie',
  // The Markdown viewer and the PDF card (presentation/viewers/).
  'markdown_copied': 'Gekopieer',
  'pdf_x_pages': 'PDF · {0} bladsye',
  'pdf_open': 'Maak oop',
  // Blind mode (presentation/blind/).
  'blind_answered': 'Beantwoord: {0}. Ons werk daaraan.',
  'blind_ask': '{0} vra: {1} Sê een van: {2}. Of sê wat om eerder te doen. Druk volume af om te antwoord.',
  'blind_ask_big': '{0} vra',
  'blind_ask_helper': '{0} vra: {1} Iemand moet jou hiermee op die skerm help.',
  'blind_asleep': 'Slaap.',
  'blind_asleep_hint': 'Tik op die skerm of druk \'n volumeknoppie om my wakker te maak. \'n Antwoord maak my ook wakker.',
  'blind_cancelled': 'Gekanselleer.',
  'blind_heard_nothing': 'Ek het niks gehoor nie. Druk volume af om weer te probeer.',
  'blind_k_add': 'Voeg nog iets by',
  'blind_k_again': 'Sê dit weer',
  'blind_k_answer': 'Antwoord hardop',
  'blind_k_cancel': 'Kanselleer en begin oor',
  'blind_k_hear_last': 'Hoor die laaste antwoord weer',
  'blind_k_send': 'Stuur (twee gezoeme)',
  'blind_k_start': 'Begin praat',
  'blind_k_stop_answer': 'Stop en antwoord',
  'blind_k_wake_hear': 'Word wakker en hoor die laaste antwoord',
  'blind_k_wake_talk': 'Word wakker en begin praat',
  'blind_leave_hold': 'Hou aan vashou om blinde modus te verlaat.',
  'blind_left': 'Blinde modus is af.',
  'blind_listening': 'Luister…',
  'blind_listening_sub': 'Praat nou. Druk volume op om te stuur.',
  'blind_mode': 'Blinde modus',
  'blind_no_mic': 'Ek kan nie op hierdie foon hoor nie. Vra iemand om die mikrofoon vir {0} toe te laat.',
  'blind_no_reply_yet': 'Nog geen antwoord nie.',
  'blind_problem': 'Iets het skeefgeloop. Druk volume af om weer te probeer.',
  'blind_ready': 'Druk volume af om te praat.',
  'blind_ready_sub': 'Een gezoem beteken ek luister.',
  'blind_reply': 'Antwoord',
  'blind_sent': 'Gestuur. Ons werk daaraan.',
  'blind_sent_sub': 'Die antwoord word uitgespreek sodra dit kom.',
  'blind_state_ask': 'VRA JOU',
  'blind_state_asleep': 'Slaap',
  'blind_state_listening': 'LUISTER  {0}',
  'blind_state_problem': 'Probleem',
  'blind_state_ready': 'Gereed',
  'blind_state_sent': 'Gestuur',
  'blind_state_speaking': 'PRAAT',
  'blind_vol_down': 'Vol −',
  'blind_vol_up': 'Vol +',
  'blind_welcome': 'Blinde modus. Jy praat met {0}. Druk volume af om te praat. Hou albei volumeknoppies drie sekondes vas om blinde modus te verlaat.',
  // One press (presentation/blind/one_press.dart). In one_press_intro {0} is who
  // the person talks to and {1} the app; in one_press_done and _sub {0} is who;
  // in one_press_skipped {0} is where in the app; in the rest {0} is the app.
  'one_press_ask_someone': 'Jou foon het nie sy instellings oopgemaak nie. Vra iemand om Instellings oop te maak, dan Apps, dan Verstek-apps, dan Digitale-assistent-app, en {0} te kies.',
  'one_press_big': 'Nog een stap: een druk',
  'one_press_done': 'Een druk is opgestel. Druk en hou jou assistent-knoppie in enige app om met {0} te praat.',
  'one_press_failed': 'Jou foon het nie sy instellings oopgemaak nie. Maak Instellings oop, dan Apps, dan Verstek-apps, dan Digitale-assistent-app.',
  'one_press_intro': 'Blinde modus is aan vir {0}. Nog een stap: stel een druk op, sodat jy {0} uit enige app kan oproep deur jou foon se assistent-knoppie vas te hou. Druk volume af of tik op die skerm, en ek maak jou foon se assistent-instellings oop. Kies daar Digitale-assistent-app, kies dan {1}, en gaan dan terug na {1}. Druk volume op om dit weer te hoor. Hou albei volumeknoppies drie sekondes vas om oor te slaan.',
  'one_press_k_skip': 'Hou albei drie sekondes vas om oor te slaan',
  'one_press_not_now': 'Nie nou nie',
  'one_press_not_yet': '{0} is nog nie jou assistent-app nie. Druk volume af om die instellings weer oop te maak, of hou albei volumeknoppies drie sekondes vas om oor te slaan.',
  'one_press_open': 'Maak assistent-instellings oop',
  'one_press_opening': 'Ek maak jou assistent-instellings oop. Kies Digitale-assistent-app, kies dan {0}, en gaan dan terug na {0}.',
  'one_press_skip_hold': 'Hou aan om een druk oor te slaan.',
  'one_press_skipped': 'Oorgeslaan. Jy kan een druk later onder {0} opstel.',
  'one_press_state': 'Een druk',
  'one_press_step1': 'Maak jou foon se digitale-assistent-instellings oop',
  'one_press_step2': 'Kies {0} as jou digitale-assistent-app',
  'one_press_step3': 'Kom terug na {0}',
  'one_press_sub': 'Hou jou foon se assistent-knoppie in enige app vas om met {0} te praat.',
};
