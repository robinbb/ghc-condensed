{-# OPTIONS_GHC -fdefer-type-errors #-}
{-# LANGUAGE TemplateHaskell #-}

module T7276 where

import Prelude  -- prelude-imports: no dump; list the names by hand

x = $( [d| y = 3 |] )
