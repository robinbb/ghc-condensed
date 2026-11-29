{-# LANGUAGE RecordWildCards #-}
module T25056 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import T25056b

foo :: T -> ()
foo (T { unT = x }) = x
