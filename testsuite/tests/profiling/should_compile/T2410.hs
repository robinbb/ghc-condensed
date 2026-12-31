{-# OPTIONS_GHC -Wno-deprecations #-}
module C where

 import Prelude

 data Complex a = !a :+ !a
     deriving (Eq, Show)

 instance  (RealFloat a) => Num (Complex a)  where
     {-# SPECIALISE instance Num (Complex Float) #-}
     {-# SPECIALISE instance Num (Complex Double) #-}
     (x :+ y) + (x' :+ y')   =  (x + x') :+ (y + y')
     (*) = error "*: not implemented"
     abs = error "abs: not implemented"
     signum = error "signum: not implemented"
     fromInteger = error "fromInteger: not implemented"
     negate = error "negate: not implemented"
