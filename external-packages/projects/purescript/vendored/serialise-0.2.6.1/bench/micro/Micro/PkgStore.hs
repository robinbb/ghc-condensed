{-# OPTIONS_GHC -fno-warn-orphans -fsimpl-tick-factor=500 #-}
module Micro.PkgStore (serialise, deserialise) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Micro.Types
import Data.Store as Store
import Data.ByteString as BS

serialise :: Tree -> BS.ByteString
serialise pkgs = Store.encode pkgs

deserialise :: BS.ByteString -> Tree
deserialise = (\(Right x) -> x) . Store.decode

instance Store Tree

