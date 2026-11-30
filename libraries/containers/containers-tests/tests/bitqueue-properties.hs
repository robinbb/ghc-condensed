{-# LANGUAGE BangPatterns #-}

import Prelude (fromInteger)
import Data.List (map, (++))
import Data.Bool (Bool)
import Data.Function (($))
import Data.Functor ((<$>))
import Data.Eq (Eq((==)))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (IO)
import Prelude (Num((-)))
import qualified Data.List as List
import Test.Tasty
import Test.Tasty.QuickCheck
import Utils.Containers.Internal.BitUtil (wordSize)
import Utils.Containers.Internal.BitQueue
    ( BitQueue
    , emptyQB
    , snocQB
    , buildQ
    , toListQ )

default (Int)

main :: IO ()
main = defaultMain $ testGroup "bitqueue-properties" $ map testNum [0..(wordSize - 2)]

testNum :: Int -> TestTree
testNum n = testProperty ("Size "++show n) (prop_n n)

prop_n :: Int -> Gen Bool
prop_n n = checkList <$> vectorOf n (arbitrary :: Gen Bool)
  where
    checkList :: [Bool] -> Bool
    checkList values = toListQ q == values
      where
        q :: BitQueue
        !q = buildQ $ List.foldl' snocQB emptyQB values
