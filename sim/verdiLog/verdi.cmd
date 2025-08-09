simSetSimulator "-vcssv" -exec \
           "/home1/BPRN11/IRUdumula/VLSI_RN/SV_LABS/dff_project/sim/simv" \
           -args \
           "-a vcs.log -cm_dir ./cov1 +ntb_random_seed=4137323363 +TEST1"
debImport "-dbdir" \
          "/home1/BPRN11/IRUdumula/VLSI_RN/SV_LABS/dff_project/sim/simv.daidir"
debLoadSimResult \
           /home1/BPRN11/IRUdumula/VLSI_RN/SV_LABS/dff_project/sim/wave_file1.fsdb
wvCreateWindow
verdiSetActWin -dock widgetDock_MTB_SOURCE_TAB_1
srcHBSelect "top.DUV" -win $_nTrace1
srcSetScope "top.DUV" -delim "." -win $_nTrace1
srcHBSelect "top.DUV" -win $_nTrace1
verdiSetActWin -dock widgetDock_<Inst._Tree>
verdiSetActWin -dock widgetDock_<Signal_List>
srcSignalViewSelectAll -curPage
srcSignalViewAddSelectedToWave -win $_nTrace1 -clipboard
wvDrop -win $_nWave2
srcSignalView -off
verdiDockWidgetMaximize -dock windowDock_nWave_2
verdiSetActWin -win $_nWave2
wvZoomAll -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
wvZoomIn -win $_nWave2
wvSetCursor -win $_nWave2 265.416223 -snap {("G1" 2)}
wvSetCursor -win $_nWave2 256.061170 -snap {("G1" 2)}
wvSetCursor -win $_nWave2 253.922872 -snap {("G1" 1)}
wvSetCursor -win $_nWave2 258.466755 -snap {("G1" 2)}
wvZoomIn -win $_nWave2
wvZoomOut -win $_nWave2
wvSetCursor -win $_nWave2 268.623670 -snap {("G1" 2)}
wvSetCursor -win $_nWave2 270.761968 -snap {("G1" 1)}
wvSetCursor -win $_nWave2 260.070479 -snap {("G1" 1)}
debExit
