import Data.List (all, and, any, break, concat, concatMap, cycle, drop,
                  dropWhile, elem, filter, foldl, foldl', foldl1, foldr,
                  foldr1, iterate, length, lines, lookup, map, maximum,
                  minimum, notElem, null, or, product, repeat, replicate,
                  reverse, scanl, scanl1, scanr, scanr1, span, splitAt, sum,
                  take, takeWhile, unlines, unwords, unzip, unzip3, words,
                  zip, zip3, zipWith, zipWith3, (++), (!!))
import Data.Maybe (Maybe(Just, Nothing), maybe)
import Data.Either (Either(Left, Right), either)
import Data.Tuple (curry, fst, snd, uncurry)
import Data.Bool (Bool(False, True), not, otherwise, (&&), (||))
import Data.Char (Char)
import Data.Function (const, flip, id, ($), (.))
import Data.Functor (Functor((<$), fmap), (<$>))
import Control.Monad (Monad((>>), (>>=), return), MonadFail(fail), mapM,
                      mapM_, sequence, sequence_, (=<<))
import Control.Applicative (Applicative((*>), (<*), (<*>), liftA2, pure))
import Data.Foldable (Foldable(foldMap))
import Data.Traversable (Traversable(sequenceA, traverse))
import Data.Eq (Eq((/=), (==)))
import Data.Ord (Ord((<), (<=), (>), (>=), compare, max, min),
                 Ordering(EQ, GT, LT))
import Data.Bounded (Bounded(maxBound, minBound))
import Data.Enum (Enum(enumFrom, enumFromThen, enumFromThenTo, enumFromTo,
                    fromEnum, pred, succ, toEnum))
import Data.Int (Int)
import Data.Word (Word)
import Data.String (String)
import Data.Ratio (Rational)
import Data.Semigroup (Semigroup((<>)))
import Data.Monoid (Monoid(mappend, mconcat, mempty))
import Text.Read (Read(readList, readsPrec), ReadS, lex, read, readParen,
                  reads)
import Text.Show (Show(show, showList, showsPrec), ShowS, showChar,
                  showParen, showString, shows)
import System.IO (FilePath, IO, appendFile, getChar, getContents, getLine,
                  interact, print, putChar, putStr, putStrLn, readFile,
                  readIO, readLn, writeFile)
import Prelude (Double, Float, Floating((**), acos, acosh, asin, asinh,
                  atan, atanh, cos, cosh, exp, log, logBase, pi, sin, sinh,
                  sqrt, tan, tanh), Fractional((/), fromRational, recip),
                IOError, Integer,
                Integral(div, divMod, mod, quot, quotRem, rem, toInteger),
                Num((*), (+), (-), abs, fromInteger, negate, signum),
                Real(toRational), RealFloat(atan2, decodeFloat, encodeFloat,
                  exponent, floatDigits, floatRadix, floatRange,
                  isDenormalized, isIEEE, isInfinite, isNaN, isNegativeZero,
                  scaleFloat, significand),
                RealFrac(ceiling, floor, properFraction, round, truncate),
                asTypeOf, error, errorWithoutStackTrace, even, fromIntegral,
                gcd, ioError, lcm, odd, realToFrac, seq, subtract,
                undefined, until, userError, ($!), (^), (^^), type (~))
import           Control.Concurrent ( threadDelay )
import           Control.Monad.IO.Class ( liftIO )
import           Hedgehog
import qualified Hedgehog.Gen as Gen
import qualified Hedgehog.Range as Range
import           Test.Tasty
import           Test.Tasty.ExpectedFailure
import           Test.Tasty.Hedgehog

-- n.b. running via `cabal v2-test` outputs plaintext, but running via
-- `cabal v2-run test:expected-fail-tests` will generate colorized
-- output.  It's adviseable to visually inspect this output to ensure
-- that "PASS (unexpected)" is rendered in Red and "FAIL (expected)"
-- is rendered in Green.

main = defaultMain $
  localOption (mkTimeout 1000000) $  -- 1s
  testGroup "Expected Hedgehog Failures" $
  [ testProperty "good" $ property $ success
  , expectFail $ testProperty "rarely good" $ property $ do
      xs <- forAll $ Gen.list (Range.linear 0 10) Gen.alpha
      reverse xs === xs

  -- n.b. uncomment this to observe the results of a test that was
  -- expected to fail but actually passes.
  -- , expectFail $ testProperty "surprisingly good" $ property $ success

  , expectFail $ testProperty "giving up" $ property $ discard

  , expectFail $ expectFail $ testProperty "the failure of a failure is my good" $
    property $ success

  , expectFail $ testProperty "throws failure" $
    property $ fail "bad"

  , expectFail $ testProperty "too slow" $
    property $ do
      liftIO $ threadDelay 2000000
      success
  ]
