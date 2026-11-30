import Control.Monad (fail)
import Prelude (fromInteger, fromRational, negate)
import Data.List (concatMap, lines, map, null, (++))
import Data.Maybe (Maybe(Just, Nothing), maybe)
import Data.Either (Either(Left, Right), either)
import Data.Tuple (fst)
import Data.Bool (Bool(False, True), not)
import Data.Function (const, ($), (.))
import Data.Functor (Functor(fmap), (<$>))
import Control.Monad (Monad(return, (>>), (>>=)), mapM_)
import Control.Applicative (Applicative((<*>)))
import Data.Eq (Eq((==)))
import Data.String (String)
import Data.Semigroup (Semigroup((<>)))
import Text.Show (Show)
import System.IO (FilePath, IO, putStrLn)
import Prelude (Integer, Num((+)))
import Hedgehog
import Test.Tasty
import Test.Tasty.HUnit
import Test.Tasty.Hedgehog

import qualified Hedgehog.Gen as Gen
import qualified Hedgehog.Range as Range


main :: IO ()
main = defaultMain tests


tests :: TestTree
tests = testGroup "Tests" [unitTests, properties]


unitTests :: TestTree
unitTests = testGroup "Unit Tests" [testCase "2+2 = 4" testAddition]
  where
    testAddition :: Assertion
    testAddition = (2 + 2) @?= (4 :: Integer)


properties :: TestTree
properties =
    testGroup
        "Properties"
        [testProperty "Addition is Communative" testAdditionCommunative]
  where
    testAdditionCommunative :: Property
    testAdditionCommunative = property $ do
        let genInt = Gen.int $ Range.linear 0 9001
        (a, b) <- forAll $ (,) <$> genInt <*> genInt
        (a + b) === (b + a)
