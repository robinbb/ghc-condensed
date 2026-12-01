{-# LANGUAGE MagicHash, UnliftedDatatypes #-}

module T20187b where

import GHC.Exts

type IntU :: UnliftedType
data IntU = IntU Int#

data T = T !IntU
