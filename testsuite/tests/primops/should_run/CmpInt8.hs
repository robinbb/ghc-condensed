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

import Data.Int
import Data.List (findIndex)
import GHC.Exts


-- Having a wrapper gives us two things:
-- * it's easier to test everything (no need for code using raw primops)
-- * we test the deriving mechanism for Int8#
data TestInt8 = T8 Int8#
    deriving (Eq, Ord)

mkT8 :: Int -> TestInt8
mkT8 (I# a) = T8 (intToInt8# a)

main :: IO ()
main = do
    let input = [ (a, b) | a <- allInt8, b <- allInt8 ]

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

allInt8 :: [Int]
allInt8 = [ minInt8 .. maxInt8 ]

minInt8 :: Int
minInt8 = fromIntegral (minBound :: Int8)

maxInt8 :: Int
maxInt8 = fromIntegral (maxBound :: Int8)
