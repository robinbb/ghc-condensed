{-# LANGUAGE BangPatterns #-}
{-# LANGUAGE MagicHash #-}

module Main where

import Control.Monad ((>>))

import Data.List (zip, (++), (!!))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Function (($))
import Data.Eq (Eq((/=), (==)))
import Data.Ord (Ord((<), (<=), (>), (>=)))
import Data.Bounded (Bounded(maxBound, minBound))
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)
import Prelude (error, fromIntegral)

import Data.Word
import Data.List (findIndex)
import GHC.Exts


-- Having a wrapper gives us two things:
-- * it's easier to test everything (no need for code using raw primops)
-- * we test the deriving mechanism for Word8#
data TestWord8 = T8 Word8#
    deriving (Eq, Ord)

mkT8 :: Word -> TestWord8
mkT8 (W# a) = T8 (wordToWord8# a)

main :: IO ()
main = do
    let input = [ (a, b) | a <- allWord8, b <- allWord8 ]

    --
    -- (==)
    --
    let expected = [ a == b | (a, b) <- input ]
        actual = [ mkT8 a == mkT8 b | (a, b) <- input ]
    checkResults "(==)" input expected actual

    --
    -- (/=)
    --
    let expected' = [ a /= b | (a, b) <- input ]
        actual' = [ mkT8 a /= mkT8 b | (a, b) <- input ]
    checkResults "(/=)" input expected' actual'

    --
    -- (<)
    --
    let expected'' = [ a < b | (a, b) <- input ]
        actual'' = [ mkT8 a < mkT8 b | (a, b) <- input ]
    checkResults "(<)" input expected'' actual''

    --
    -- (>)
    --
    let expected1 = [ a > b | (a, b) <- input ]
        actual1 = [ mkT8 a > mkT8 b | (a, b) <- input ]
    checkResults "(>)" input expected1 actual1

    --
    -- (<=)
    --
    let expected2 = [ a <= b | (a, b) <- input ]
        actual2 = [ mkT8 a <= mkT8 b | (a, b) <- input ]
    checkResults "(<=)" input expected2 actual2

    --
    -- (>=)
    --
    let expected3 = [ a >= b | (a, b) <- input ]
        actual3 = [ mkT8 a >= mkT8 b | (a, b) <- input ]
    checkResults "(>=)" input expected3 actual3

checkResults
    :: (Eq a, Eq b, Show a, Show b) => String -> [a] -> [b] -> [b] -> IO ()
checkResults test inputs expected actual =
    case findIndex (\(e, a) -> e /= a) (zip expected actual) of
        Nothing -> putStrLn $ "Pass: " ++ test
        Just i -> error $
            "FAILED: " ++ test ++ " for input: " ++ show (inputs !! i)
              ++ " expected: " ++ show (expected !! i)
              ++ " but got: " ++ show (actual !! i)

allWord8 :: [Word]
allWord8 = [ minWord8 .. maxWord8 ]

minWord8 :: Word
minWord8 = fromIntegral (minBound :: Word8)

maxWord8 :: Word
maxWord8 = fromIntegral (maxBound :: Word8)
