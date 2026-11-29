{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE GADTs, ImpredicativeTypes #-}

-- Test #3163

module Report where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Taker a where
    Unreached :: Taker (forall s. s)

