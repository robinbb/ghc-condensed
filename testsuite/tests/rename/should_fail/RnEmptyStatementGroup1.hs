{-# LANGUAGE TransformListComp #-}

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

one = [() | then ()]

two = do
