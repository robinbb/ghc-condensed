{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ViewPatterns #-}

module BlockCipher.CamelliaSpec (spec) where

import Control.Monad ((>>))
import Data.String (fromString)
import Prelude (fromInteger)

import Data.List (map, replicate)
import Data.Function (($))
import Data.Int (Int)
import Prelude (fromIntegral, undefined)

import BlockCipher
import Imports ()
import Test.Hspec

import Control.Exception (evaluate)
import Crypto.Cipher.Camellia
import Crypto.Cipher.Types
import Crypto.Error (throwCryptoError)
import qualified Data.ByteString as B

vectors_camellia128 =
    [ KAT_ECB
        (B.replicate 16 0)
        (B.replicate 16 0)
        ( B.pack
            [ 0x3d
            , 0x02
            , 0x80
            , 0x25
            , 0xb1
            , 0x56
            , 0x32
            , 0x7c
            , 0x17
            , 0xf7
            , 0x62
            , 0xc1
            , 0xf2
            , 0xcb
            , 0xca
            , 0x71
            ]
        )
    , KAT_ECB
        ( B.pack
            [ 0x01
            , 0x23
            , 0x45
            , 0x67
            , 0x89
            , 0xab
            , 0xcd
            , 0xef
            , 0xfe
            , 0xdc
            , 0xba
            , 0x98
            , 0x76
            , 0x54
            , 0x32
            , 0x10
            ]
        )
        ( B.pack
            [ 0x01
            , 0x23
            , 0x45
            , 0x67
            , 0x89
            , 0xab
            , 0xcd
            , 0xef
            , 0xfe
            , 0xdc
            , 0xba
            , 0x98
            , 0x76
            , 0x54
            , 0x32
            , 0x10
            ]
        )
        ( B.pack
            [ 0x67
            , 0x67
            , 0x31
            , 0x38
            , 0x54
            , 0x96
            , 0x69
            , 0x73
            , 0x08
            , 0x57
            , 0x06
            , 0x56
            , 0x48
            , 0xea
            , 0xbe
            , 0x43
            ]
        )
    ]

kats128 = defaultKATs{kat_ECB = vectors_camellia128}

-- | Every vector here is one block long.  ECB is the block operation applied
-- to each block and nothing else, so say that too, and say what happens to a
-- message that is not whole blocks.
manyBlockTests :: Spec
manyBlockTests =
    describe "several blocks" $ do
        it "ECB of a message is ECB of its blocks" $
            ecbEncrypt ctx message `shouldBe` B.concat (map (ecbEncrypt ctx) blocks)
        it "and the same going back" $
            ecbDecrypt ctx cipherText
                `shouldBe` B.concat (map (ecbDecrypt ctx) cipherBlocks)
        it "a message of 64 KiB still decrypts to itself" $
            ecbDecrypt ctx (ecbEncrypt ctx big) `shouldBe` big
        it "a message that is not whole blocks is refused" $
            -- the tail of the answer used to be whatever was in the buffer it
            -- was allocated in
            evaluate (B.length (ecbEncrypt ctx (B.take 20 message)))
                `shouldThrow` anyErrorCall
  where
    ctx = throwCryptoError (cipherInit (B.replicate 16 0x2b)) :: Camellia128
    message = B.pack (map fromIntegral [1 .. 80 :: Int])
    blocks = [B.take 16 (B.drop i message) | i <- [0, 16 .. 64]]
    cipherText = ecbEncrypt ctx message
    cipherBlocks = [B.take 16 (B.drop i cipherText) | i <- [0, 16 .. 64]]
    big = B.concat (replicate 819 message)

spec :: Spec
spec = do
    testBlockCipher kats128 (undefined :: Camellia128)
    manyBlockTests
