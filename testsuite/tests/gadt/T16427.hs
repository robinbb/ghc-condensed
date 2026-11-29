{-# LANGUAGE GADTs #-}

module T16427 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data D where C :: Int -> forall b . b -> D
