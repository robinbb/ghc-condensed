-- Mark I lazy wheel-sieve.
-- Colin Runciman (colin@cs.york.ac.uk); March 1996.
-- See article "Lazy wheel sieves and spirals of primes" (to appear, JFP).

import Control.Monad (fail, (>>=))
import Prelude (fromInteger, maybe)
import Prelude (error)
import Data.List (zipWith, (++), (!!))
import Data.Bool (Bool(True), (&&), (||))
import Data.Function (const, ($))
import Data.Ord (Ord(min, (<=), (>)))
import Data.Int (Int)
import Text.Read (read)
import System.IO (print)
import Prelude (Integral(mod), Num((*), (+), (-)))
import System.Environment
import Control.Monad (forM_)
import qualified Data.List.NonEmpty as NE


data Wheel = Wheel Int [Int]


prime :: Int -> Int
prime n = primes !! n
  where
    primes = sieve (wheels primes) primes (squares primes) n

sieve (Wheel s ns:ws) ps qs input =
  -- It's always the case that input*input > head ps,
  -- but GHC doesn't know that. We do this so that stuff
  -- isn't floated to top-level into a CAF.
  [n' | o <- s:[s*2,s*3..(min (input*input) (maybe (error "head: empty list") NE.head (NE.nonEmpty ps)-1))*s],
        n <- ns,
        n'<- [n+o], noFactor n']
  ++
  sieve ws (maybe (error "tail: empty list") NE.tail (NE.nonEmpty ps)) (maybe (error "tail: empty list") NE.tail (NE.nonEmpty qs)) input
  where
  noFactor = if s<=2 then const True else notDivBy ps qs
sieve _ _ _ _ = error "sieve: unexpected arguments"

notDivBy (p:ps) (q:qs) n =
  q > n || n `mod` p > 0 && notDivBy ps qs n
notDivBy _ _ _ = error "notDivBy: unexpected arguments"

squares :: [Int] -> [Int]
squares ps = [p*p | p<-ps]

wheels :: [Int] -> [Wheel]
wheels ps = ws
  where
    ws = Wheel 1 [1] : zipWith nextSize ws ps

nextSize (Wheel s ns) p =
  Wheel (s*p) ns'
  where
  ns' = [n' | o <- [0,s..(p-1)*s],
              n <- ns,
              n' <- [n+o], n'`mod`p > 0]

main = forM_ [1..100] $ const $ do
        [arg] <- getArgs
        print (prime (read arg))
