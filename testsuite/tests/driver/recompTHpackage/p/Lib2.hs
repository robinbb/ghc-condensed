{-# LANGUAGE TemplateHaskell #-}
module Lib where

import Prelude  -- prelude-imports: no dump; list the names by hand

{-# NOINLINE p #-}
p = [| 2 |]

