{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE TypeAbstractions #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE ExistentialQuantification #-}
{-# OPTIONS_GHC -Werror=name-shadowing #-}

module Main where

import Data.Maybe (Maybe(Just, Nothing))
import Data.String (String)
import Data.Monoid (Monoid(mempty))
import System.IO (print)

-- Shouldn't work because we don't accept multiple occurrences of a binding variable.
foo :: forall a. Monoid a => Maybe a -> a
foo (Nothing @a) = (mempty :: a)
foo (Just @a x) = (x :: a)

main = do
  print (foo @String Nothing)
