#!/bin/sh
# 摄像头 34 处 dd
#   31 处 → b0 01 c3 90 90（mov al,1; ret）恒 true（能力放开）
#   3 处 webcamInteriorOnlyMode → b0 00 c3 90 90 恒 false
#     （原版仅 JP 返回 true = 只准看车内；CN 原版是 false，恒 false 即“不限区域”）
# 用法: 在车端设置 CG/CV/CS 后 bash 本文件（按顺序）
#   CG = libQtCarGUI.so 的打了补丁的副本（/var/car-menu/libGUI.patch）
#   CV = libQtCarVAPI.so 的打了补丁的副本（/var/car-menu/libVAPI.patch）
#   CS = QtCarServer    的打了补丁的副本（/var/car-menu/QtCarServer.patch）
bset() { printf '\xb0\x01\xc3\x90\x90' | dd of="$1" bs=1 seek="$2" conv=notrunc; }
bfalse() { printf '\xb0\x00\xc3\x90\x90' | dd of="$1" bs=1 seek="$2" conv=notrunc; }
[ -n "$CG" ] && bset "$CG" 63913808   # GUI hasWebcamCapabilities
[ -n "$CG" ] && bset "$CG" 63914208   # GUI hasWebcamFeature
[ -n "$CG" ] && bset "$CG" 63868768   # GUI hasMobileDashcamViewer
[ -n "$CG" ] && bset "$CG" 63868896   # GUI mobileDashcamViewerEnabled
[ -n "$CG" ] && bset "$CG" 55742960   # GUI WebCamSettings::isAvailable
[ -n "$CG" ] && bset "$CG" 63913936   # GUI webcamSupportsSummon
[ -n "$CG" ] && bfalse "$CG" 63914576 # GUI webcamInteriorOnlyMode  → 恒 false（取消仅内舱）
[ -n "$CG" ] && bset "$CG" 63964320   # GUI hasSentryPreviewsFeature
[ -n "$CG" ] && bset "$CG" 63964368   # GUI hasSentryPreviewsEnabled
[ -n "$CG" ] && bset "$CG" 63912960   # GUI webcamSupportsSelfie
[ -n "$CG" ] && bset "$CG" 63867408   # GUI isCabinCameraEnabled
[ -n "$CG" ] && bset "$CG" 63869424   # GUI remotePhotoboothEnabled
[ -n "$CV" ] && bset "$CV" 7612240   # VAPI hasWebcamCapabilities
[ -n "$CV" ] && bset "$CV" 7612640   # VAPI hasWebcamFeature
[ -n "$CV" ] && bset "$CV" 7567200   # VAPI hasMobileDashcamViewer
[ -n "$CV" ] && bset "$CV" 7567328   # VAPI mobileDashcamViewerEnabled
[ -n "$CV" ] && bset "$CV" 7612368   # VAPI webcamSupportsSummon
[ -n "$CV" ] && bfalse "$CV" 7613008 # VAPI webcamInteriorOnlyMode  → 恒 false
[ -n "$CV" ] && bset "$CV" 7662752   # VAPI hasSentryPreviewsFeature
[ -n "$CV" ] && bset "$CV" 7662800   # VAPI hasSentryPreviewsEnabled
[ -n "$CV" ] && bset "$CV" 7611392   # VAPI webcamSupportsSelfie
[ -n "$CV" ] && bset "$CV" 7565840   # VAPI isCabinCameraEnabled
[ -n "$CV" ] && bset "$CV" 7567856   # VAPI remotePhotoboothEnabled
[ -n "$CS" ] && bset "$CS" 12732768   # QCS hasWebcamCapabilities
[ -n "$CS" ] && bset "$CS" 12733296   # QCS hasWebcamFeature
[ -n "$CS" ] && bset "$CS" 12682176   # QCS hasMobileDashcamViewer
[ -n "$CS" ] && bset "$CS" 12682480   # QCS mobileDashcamViewerEnabled
[ -n "$CS" ] && bset "$CS" 12733024   # QCS webcamSupportsSummon
[ -n "$CS" ] && bfalse "$CS" 12733712 # QCS webcamInteriorOnlyMode  → 恒 false
[ -n "$CS" ] && bset "$CS" 12792528   # QCS hasSentryPreviewsFeature
[ -n "$CS" ] && bset "$CS" 12792784   # QCS hasSentryPreviewsEnabled
[ -n "$CS" ] && bset "$CS" 12731440   # QCS webcamSupportsSelfie
[ -n "$CS" ] && bset "$CS" 12683232   # QCS remotePhotoboothEnabled
[ -n "$CS" ] && bset "$CS" 12680288   # QCS isCabinCameraEnabled
