{-# LANGUAGE TemplateHaskell #-}

-- Test for sane reporting on TH code giving up.

module ShouldCompile where

import Prelude  -- prelude-imports: no dump; list the names by hand

$( fail "Code not written yet..." )
