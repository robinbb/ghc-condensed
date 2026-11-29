{-# LANGUAGE TemplateHaskell #-}
module Lib where

import Prelude  -- prelude-imports: no dump; list the names by hand

import TH

val = $(splice)
