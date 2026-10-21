/* The driver makes a fingerprinted copy of decision_choice.c with the late
 * boundary hooks below. Earlier oracle sources and modes are unchanged. */
#define WITH_TACTIC_GATE
#define WITH_ACTION_SCORE
#define WITH_SCORE_MARGIN
#define WITH_DISTANCE_ADJUST
#include "decision_late_pipeline.inc"
