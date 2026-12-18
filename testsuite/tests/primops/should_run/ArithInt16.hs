{-# LANGUAGE BangPatterns #-}
{-# LANGUAGE MagicHash #-}
{-# LANGUAGE UnboxedTuples #-}

module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.List (zip, (++), (!!))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (not, (&&))
import Data.Function (($))
import Data.Eq (Eq((/=), (==)))
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)
import Prelude (Integral(quot, quotRem, rem), Num(negate, (*), (+), (-)),
                error, fromIntegral)

import Data.Int
import Data.List (findIndex)
import GHC.Exts

main :: IO ()
main = do

    --
    -- Check if passing Int16# on the stack works (16 parameter function will
    -- need to use stack for some of the them)
    --
    let input =
            [ ( (a + 0), (a + 1), (a + 2), (a + 3),
                (a + 4), (a + 5), (a + 6), (a + 7),
                (a + 8), (a + 9), (a + 10), (a + 11),
                (a + 12), (a + 13), (a + 14), (a + 15) )
            | a <- allInt16
            ]
        expected =
            [ toInt16
                  (a + b + c + d + e + f + g + h +
                   i + j + k + l + m + n + o + p)
            | (a, b, c, d, e, f, g, h, i, j, k, l, m, n, o, p) <- input
            ]
        actual =
            [ addMany a b c d e f g h i j k l m n o p
            | (a, b, c, d, e, f, g, h, i, j, k, l, m, n, o, p) <- input
            ]
    checkResults "passing Int16# on the stack" input expected actual

    --
    -- negateInt16#
    --
    let input'' = allInt16
        expected1 = [ toInt16 (negate a) | a <- input'' ]
        actual1 = [ apply1 negateInt16# a | a <- input'' ]
    checkResults "negateInt16#" input'' expected1 actual1

    --
    -- plusInt16#
    --
    let input1 = [ (a, b) | a <- allInt16, b <- allInt16 ]
        expected2 = [ toInt16 (a + b) | (a, b) <- input1 ]
        actual2 = [ apply2 plusInt16# a b | (a, b) <- input1 ]
    checkResults "plusInt16#" input1 expected2 actual2

    -- --
    -- -- subInt16#
    -- --
    let input2 = [ (a, b) | a <- allInt16, b <- allInt16 ]
        expected3 = [ toInt16 (a - b) | (a, b) <- input2 ]
        actual3 = [ apply2 subInt16# a b | (a, b) <- input2 ]
    checkResults "subInt16#" input2 expected3 actual3

    --
    -- timesInt16#
    --
    let input3 = [ (a, b) | a <- allInt16, b <- allInt16 ]
        expected4 = [ toInt16 (a * b) | (a, b) <- input3 ]
        actual4 = [ apply2 timesInt16# a b | (a, b) <- input3 ]
    checkResults "timesInt16#" input3 expected4 actual4

    --
    -- remInt16#
    --
    let input4 =
            [ (a, b) | a <- allInt16, b <- allInt16
            -- Don't divide by 0 or cause overflow
            , b /= 0, not (a == -32768 && b == -1)
            ]
        expected5 = [ toInt16 (a `rem` b) | (a, b) <- input4 ]
        actual5 = [ apply2 remInt16# a b | (a, b) <- input4 ]
    checkResults "remInt16#" input4 expected5 actual5

    --
    -- quotInt16#
    --
    let input5 =
            [ (a, b) | a <- allInt16, b <- allInt16
            , b /= 0, not (a == -32768 && b == -1)
            ]
        expected' = [ toInt16 (a `quot` b) | (a, b) <- input5 ]
        actual' = [ apply2 quotInt16# a b | (a, b) <- input5 ]
    checkResults "quotInt16#" input5 expected' actual'

    --
    -- quotRemInt16#
    --
    let input' =
            [ (a, b) | a <- allInt16, b <- allInt16
            , b /= 0, not (a == -32768 && b == -1)
            ]
        expected'' =
            [ (toInt16 q, toInt16 r)  | (a, b) <- input'
            , let (q, r) = a `quotRem` b
            ]
        actual'' = [ apply3 quotRemInt16# a b | (a, b) <- input' ]
    checkResults "quotRemInt16#" input' expected'' actual''


checkResults
    :: (Eq a, Eq b, Show a, Show b) => String -> [a] -> [b] -> [b] -> IO ()
checkResults test inputs expected actual =
    case findIndex (\(e, a) -> e /= a) (zip expected actual) of
        Nothing -> putStrLn $ "Pass: " ++ test
        Just i -> error $
            "FAILED: " ++ test ++ " for input: " ++ show (inputs !! i)
              ++ " expected: " ++ show (expected !! i)
              ++ " but got: " ++ show (actual !! i)

-- testing across the entire Int16 range blows the memory,
-- hence choosing a smaller range
allInt16 :: [Int]
allInt16 = [ -50 .. 50 ]

toInt16 :: Int -> Int
toInt16 a = fromIntegral (fromIntegral a :: Int16)

addMany#
    :: Int16# -> Int16# -> Int16# -> Int16#
    -> Int16# -> Int16# -> Int16# -> Int16#
    -> Int16# -> Int16# -> Int16# -> Int16#
    -> Int16# -> Int16# -> Int16# -> Int16#
    -> Int16#
addMany# a b c d e f g h i j k l m n o p =
    a `plusInt16#` b `plusInt16#` c `plusInt16#` d `plusInt16#`
    e `plusInt16#` f `plusInt16#` g `plusInt16#` h `plusInt16#`
    i `plusInt16#` j `plusInt16#` k `plusInt16#` l `plusInt16#`
    m `plusInt16#` n `plusInt16#` o `plusInt16#` p
{-# NOINLINE addMany# #-}

addMany
    :: Int -> Int -> Int -> Int
    -> Int -> Int -> Int -> Int
    -> Int -> Int -> Int -> Int
    -> Int -> Int -> Int -> Int
    -> Int
addMany (I# a) (I# b) (I# c) (I# d)
        (I# e) (I# f) (I# g) (I# h)
        (I# i) (I# j) (I# k) (I# l)
        (I# m) (I# n) (I# o) (I# p)
            = I# (int16ToInt# int16)
  where
    !int16 = addMany#
                (intToInt16# a) (intToInt16# b) (intToInt16# c) (intToInt16# d)
                (intToInt16# e) (intToInt16# f) (intToInt16# g) (intToInt16# h)
                (intToInt16# i) (intToInt16# j) (intToInt16# k) (intToInt16# l)
                (intToInt16# m) (intToInt16# n) (intToInt16# o) (intToInt16# p)
{-# NOINLINE addMany #-}

-- Convenient and also tests higher order functions on Int16#
apply1 :: (Int16# -> Int16#) -> Int -> Int
apply1 opToTest (I# a) = I# (int16ToInt# (opToTest (intToInt16# a)))
{-# NOINLINE apply1 #-}

apply2 :: (Int16# -> Int16# -> Int16#) -> Int -> Int -> Int
apply2 opToTest (I# a) (I# b) =
    let (# sa, sb #) = (# intToInt16# a, intToInt16# b #)
        r = opToTest sa sb
    in I# (int16ToInt# r)
{-# NOINLINE apply2 #-}

apply3 :: (Int16# -> Int16# -> (# Int16#, Int16# #)) -> Int -> Int -> (Int, Int)
apply3 opToTest (I# a) (I# b) =
    let (# sa, sb #) = (# intToInt16# a, intToInt16# b #)
        (# ra, rb #) = opToTest sa sb
    in (I# (int16ToInt# ra), I# (int16ToInt# rb))
{-# NOINLINE apply3 #-}

instance
        (Eq a, Eq b, Eq c, Eq d, Eq e, Eq f, Eq g, Eq h,
         Eq i, Eq j, Eq k, Eq l, Eq m, Eq n, Eq o, Eq p)
      => Eq (a, b, c, d, e, f, g, h, i, j, k, l, m, n, o, p) where
    (a1, b1, c1, d1, e1, f1, g1, h1, i1, j1, k1, l1, m1, n1, o1, p1) ==
        (a2, b2, c2, d2, e2, f2, g2, h2, i2, j2, k2, l2, m2, n2, o2, p2) =
            a1 == a2 && b1 == b2 && c1 == c2 && d1 == d2 &&
            e1 == e2 && f1 == f2 && g1 == g2 && h1 == h2 &&
            i1 == i2 && j1 == j2 && k1 == k2 && l1 == l2 &&
            m1 == m2 && n1 == n2 && o1 == o2 && p1 == p2

instance
        (Show a, Show b, Show c, Show d, Show e, Show f, Show g, Show h,
         Show i, Show j, Show k, Show l, Show m, Show n, Show o, Show p)
      => Show (a, b, c, d, e, f, g, h, i, j, k, l, m, n, o, p) where
    show (a, b, c, d, e, f, g, h, i, j, k, l, m, n, o, p) =
        "(" ++ show a ++ "," ++ show b ++ "," ++ show c ++ "," ++ show d ++
        "," ++ show e ++ "," ++ show f ++ "," ++ show g ++ "," ++ show h ++
        "," ++ show i ++ "," ++ show j ++ "," ++ show k ++ "," ++ show l ++
        "," ++ show m ++ "," ++ show n ++ "," ++ show o ++ "," ++ show p ++
        ")"
