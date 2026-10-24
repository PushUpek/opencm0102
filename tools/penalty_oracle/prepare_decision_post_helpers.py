"""Continue original null-context direction and role queries to the next boundary."""
from run import ROOT
from prepare_decision_post_route import prepare as prepare_post
from run_decision_late_step import replace_once as once


def prepare():
    prepare_post()
    code = (ROOT/'build/decision_execution_post_route.inc').read_text()
    code = once(code, 'static void post_setup(void){',
                (ROOT/'tools/penalty_oracle/decision_post_helpers_hooks.inc').read_text()+'\nstatic void post_setup(void){\n helpers_setup();')
    code = once(code, 'late_stop(0x70ee2e,(unsigned char[]){0xe8,0x2d,0x0e,0xfc,0xff},post_direction_stop);', '(void)post_direction_stop;')
    code = once(code, 'late_stop(0x70f7d4,(unsigned char[]){0xe8,0xe7,0x40,0xfb,0xff},post_role_stop);', '(void)post_role_stop;')
    code = once(code, 'memset(post_values,0,sizeof(post_values));', 'memset(post_values,0,sizeof(post_values));memset(helper_values,0,sizeof(helper_values));')
    code = once(code, 'fwrite(post_values,4,19,out);}', 'fwrite(post_values,4,19,out);fwrite(helper_values,4,8,out);}')
    pipeline = (ROOT/'build/decision_execution_post_route_pipeline.inc').read_text()
    pipeline = once(pipeline, '"decision_execution_post_route.inc"', '"decision_execution_post_helpers.inc"')
    pipeline = once(pipeline, '0x53504344', '0x48504344')
    (ROOT/'build/decision_execution_post_helpers.inc').write_text(code)
    (ROOT/'build/decision_execution_post_helpers_pipeline.inc').write_text(pipeline)
    package = ROOT/'build/check_decision_execution_post_helpers_sources'
    package.mkdir(exist_ok=True)
    (package/'main.odin').write_text((ROOT/'tools/check_decision_execution_post_helpers/main.odin').read_text())
    (package/'fixture.odin').write_text((ROOT/'tools/check_choice_caller/full_replay.odin').read_text())
    return package
