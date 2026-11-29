{-# LANGUAGE StaticPointers #-}

module RnStaticPointersFail01 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f x = static x
