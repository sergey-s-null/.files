return {
    simple = hl.dsp.exec_cmd("fish -c screenshot"),
    modify_before_save = hl.dsp.exec_cmd("fish -c screenshot-modify"),
    pin = hl.dsp.exec_cmd("fish -c screenshot-pin"),
}
