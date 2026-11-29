{-# LANGUAGE TypeFamilies, GeneralizedNewtypeDeriving,
             FunctionalDependencies #-}

-- tests axiom roles

module Roles13 where

import Data.Int (Int)

newtype Age = MkAge Int
newtype Wrap a = MkWrap a

convert :: Wrap Age -> Int
convert (MkWrap (MkAge i)) = i
