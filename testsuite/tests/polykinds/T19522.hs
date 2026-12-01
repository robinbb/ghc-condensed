{-# LANGUAGE MagicHash #-}
{-# LANGUAGE TypeApplications #-}
module Bug where

import GHC.Exts

f :: Int -> Int
f x = unsafeCoerce# @LiftedRep @LiftedRep @Int @Int x

