{-# LANGUAGE TypeAbstractions #-}

module T17594d where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- We want this code to check, but currently it doesn't
-- because inference mode for type abstractions is not
-- implemented yet
id' @t x = x :: t
