{-# LANGUAGE GeneralizedNewtypeDeriving,
             FunctionalDependencies #-}

-- tests axiom roles

module Roles13 where

import Prelude

newtype Age = MkAge Int
newtype Wrap a = MkWrap a

convert :: Wrap Age -> Int
convert (MkWrap (MkAge i)) = i
