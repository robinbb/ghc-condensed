{-# LANGUAGE TemplateHaskell #-}

module T9209 where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo = let $( [d| x = 5 |] ) in x
