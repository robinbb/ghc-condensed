{-# OPTIONS_GHC -w #-}
{-# LANGUAGE UndecidableInstances #-}

module ShouldCompile where


import Prelude

instance Eq (a -> b) where
     _ == _ = error "whoops"

instance Show (a -> b) where
     show = const "<fun>"

-- This is the example from #179
foo _ = show (\_ -> True)

-- This is the example from #963
instance (Num a, Monad m, Eq (m a), Show (m a)) => Num (m a) where
     (+) = error "+: not implemented"
     (*) = error "*: not implemented"
     (-) = error "-: not implemented"
     abs = error "abs: not implemented"
     signum = error "signum: not implemented"
     fromInteger = error "fromInteger: not implemented"
test = 1 True
