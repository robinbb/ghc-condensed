{-# LANGUAGE TypeFamilies #-}

module T7341 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

data Proxy a = Proxy

class C a where
  type F (a :: Type) :: Type
  op :: Proxy a -> Int

instance C [] where
  op _ = 5
