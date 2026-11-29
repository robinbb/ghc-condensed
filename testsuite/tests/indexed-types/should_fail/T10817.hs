{-# LANGUAGE TypeFamilies #-}

module T10817 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Proxy

class C a where
  type F a
  type F a = F a

instance C Bool

x :: Proxy (F Bool)
x = Proxy
