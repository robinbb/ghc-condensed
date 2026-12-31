{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# OPTIONS_GHC -Wall -Werror #-}
module Bug(P) where

import Prelude

newtype P a = P (IO a) deriving (Functor, Applicative, Monad)

