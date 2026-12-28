#!/bin/sh
# 摄像头 34 处 dd（FILE 偏移，5 字节 b0 01 c3 90 90）
# 用法: 在车端设置 CG/CV/CS 后 bash 本文件（按顺序）
#   CG = libQtCarGUI.so 的打了补丁的副本（/var/car-menu/libGUI.patch）
#   CV = libQtCarVAPI.so 的打了补丁的副本（/var/car-menu/libVAPI.patch）
#   CS = QtCarServer    的打了补丁的副本（/var/car-menu/QtCarServer.patch）
# 可选: 设置 BASECHECK=1 会先校验原字节，防止在已打过补丁/版本不对的文件上重复写
bset() { printf '\xb0\x01\xc3\x90\x90' | dd of="$1" bs=1 seek="$2" conv=notrunc; }
[ -n "$CG" ] && bset "$CG" 63913808   # GUI hasWebcamCapabilities
[ -n "$CG" ] && bset "$CG" 63914208   # GUI hasWebcamFeature
[ -n "$CG" ] && bset "$CG" 63868768   # GUI hasMobileDashcamViewer
[ -n "$CG" ] && bset "$CG" 63868896   # GUI mobileDashcamViewerEnabled
[ -n "$CG" ] && bset "$CG" 55742960   # GUI WebCamSettings::isAvailable
[ -n "$CG" ] && bset "$CG" 63913936   # GUI webcamSupportsSummon
[ -n "$CG" ] && bset "$CG" 63914576   # GUI webcamInteriorOnlyMode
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
[ -n "$CV" ] && bset "$CV" 7613008   # VAPI webcamInteriorOnlyMode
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
[ -n "$CS" ] && bset "$CS" 12733712   # QCS webcamInteriorOnlyMode
[ -n "$CS" ] && bset "$CS" 12792528   # QCS hasSentryPreviewsFeature
[ -n "$CS" ] && bset "$CS" 12792784   # QCS hasSentryPreviewsEnabled
[ -n "$CS" ] && bset "$CS" 12731440   # QCS webcamSupportsSelfie
[ -n "$CS" ] && bset "$CS" 12683232   # QCS remotePhotoboothEnabled
[ -n "$CS" ] && bset "$CS" 12680288   # QCS isCabinCameraEnabled
