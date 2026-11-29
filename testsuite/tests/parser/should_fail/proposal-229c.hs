{-# LANGUAGE NoBangPatterns #-}

module Proposal229c (f) where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- should recommend to enable BangPatterns instead of parsing as an infix operator
f !x = x
