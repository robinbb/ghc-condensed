{-# LANGUAGE StaticPointers #-}

module RnStaticPointersFail02 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f = static T

data T = TDataCons
