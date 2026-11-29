{-# LANGUAGE BangPatterns #-}

module T14761b where

import Prelude  -- prelude-imports: no dump; list the names by hand

data A = A { a :: ! Maybe Int}
