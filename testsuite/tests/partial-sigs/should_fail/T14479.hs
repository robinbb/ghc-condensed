{-# LANGUAGE PartialTypeSignatures #-}

module T14479 where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo :: Num a => a -> a
foo xxx = g xxx
  where
    g :: forall b. Num b => _ -> b
    g y = xxx + y
