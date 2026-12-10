require('tests.setup')

local test_helpers = require('tests.test_helpers')
local test_cfg_mgr = require('tests.test_config')
local test_eutils = require('tests.test_encoder_utils')
local test_mpv_encoder = require('tests.test_mpv_encoder')
local test_ffmpeg_encoder = require('tests.test_ffmpeg_encoder')
local test_encoder = require('tests.test_encoder')

print("Running helpers tests...")
test_helpers.run_tests()
print("helpers tests passed.")

print("Running config tests...")
test_cfg_mgr.run_tests()
print("config tests passed.")

print("Running encoder utility tests...")
test_eutils.run_tests()
print("encoder utility tests passed.")

print("Running mpv encoder tests...")
test_mpv_encoder.run_tests()
print("mpv encoder tests passed.")

print("Running ffmpeg encoder tests...")
test_ffmpeg_encoder.run_tests()
print("ffmpeg encoder tests passed.")

print("Running encoder facade tests...")
test_encoder.run_tests()
print("encoder facade tests passed.")

print("ALL TESTS PASSED")
