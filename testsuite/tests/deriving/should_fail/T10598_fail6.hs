{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE GeneralizedNewtypeDeriving #-}
module T10598_fail6 where

import Prelude  -- prelude-imports: no dump; list the names by hand

newtype F x = F ([x], Maybe x) deriving Functor
