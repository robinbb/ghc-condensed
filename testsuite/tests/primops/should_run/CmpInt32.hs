{-# LANGUAGE BangPatterns #-}
{-# LANGUAGE MagicHash #-}

module Main where

import Control.Monad ((>>))
import Prelude (fromInteger, negate)

import Data.List (zip, (++), (!!))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Function (($))
import Data.Eq (Eq((/=), (==)))
import Data.Ord (Ord((<), (<=), (>), (>=)))
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)
import Prelude (error)

import Data.Int
import Data.List (findIndex)
import GHC.Exts


-- Having a wrapper gives us two things:
-- * it's easier to test everything (no need for code using raw primops)
-- * we test the deriving mechanism for Int32#
data TestInt32 = T32 Int32#
    deriving (Eq, Ord)

mkT32 :: Int -> TestInt32
mkT32 (I# a) = T32 (intToInt32# a)

main :: IO ()
main = do
    let input = [ (a, b) | a <- allInt32, b <- allInt32 ]

    --
    -- (==)
    --
    let expected = [ a == b | (a, b) <- input ]
        actual = [ mkT32 a == mkT32 b | (a, b) <- input ]
    checkResults "(==)" input expected actual

    --
    -- (/=)
    --
    let expected' = [ a /= b | (a, b) <- input ]
        actual' = [ mkT32 a /= mkT32 b | (a, b) <- input ]
    checkResults "(/=)" input expected' actual'

    --
    -- (<)
    --
    let expected'' = [ a < b | (a, b) <- input ]
        actual'' = [ mkT32 a < mkT32 b | (a, b) <- input ]
    checkResults "(<)" input expected'' actual''

    --
    -- (>)
    --
    let expected1 = [ a > b | (a, b) <- input ]
        actual1 = [ mkT32 a > mkT32 b | (a, b) <- input ]
    checkResults "(>)" input expected1 actual1

    --
    -- (<=)
    --
    let expected2 = [ a <= b | (a, b) <- input ]
        actual2 = [ mkT32 a <= mkT32 b | (a, b) <- input ]
    checkResults "(<=)" input expected2 actual2

    --
    -- (>=)
    --
    let expected3 = [ a >= b | (a, b) <- input ]
        actual3 = [ mkT32 a >= mkT32 b | (a, b) <- input ]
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

-- testing across the entire Int32 range blows the memory,
-- hence choosing a smaller range
allInt32 :: [Int]
allInt32 = [ -50 .. 50 ]
