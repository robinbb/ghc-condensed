{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ViewPatterns #-}
module KAT_TripleDES (tests) where

import Data.String (fromString)

import Prelude  -- prelude-imports: no dump; list the names by hand

import Imports
import BlockCipher
import qualified Crypto.Cipher.TripleDES as TripleDES

kats = defaultKATs

tests = localOption (QuickCheckTests 5)
      $ testBlockCipher kats (undefined :: TripleDES.DES_EEE3)
