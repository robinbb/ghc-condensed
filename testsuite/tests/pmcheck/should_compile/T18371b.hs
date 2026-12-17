{-# OPTIONS_GHC -fforce-recomp #-}
{-# LANGUAGE PatternSynonyms #-}
module Lib where

type family T

pattern P :: T
pattern P <- _
{-# COMPLETE P #-}

data U = U
type instance T = U

f :: U -> ()
f P = ()
