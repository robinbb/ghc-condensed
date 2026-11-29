{-# LANGUAGE TypeFamilies, GADTs #-}

module T7175 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family F a

data G1 a where
   G1C :: F Int

data G2 a where
   G2C :: F Int
