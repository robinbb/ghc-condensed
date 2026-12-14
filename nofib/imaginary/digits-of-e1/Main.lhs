Compute the digits of "e" using continued fractions.
Original program due to Dale Thurston, Aug 2001

> module Main where
> import Prelude (error)
> import Control.Monad (fail, (>>=))
> import Prelude (fromInteger)
> import Data.Bool ((&&), (||))
> import Data.Function (($))
> import Data.Eq (Eq((==)))
> import Data.Ord (Ord((<), (<=), (>)))
> import Data.Int (Int)
> import Text.Read (read)
> import Text.Show (Show(show))
> import System.IO (print)
> import Prelude (Integer, Integral(div), Num(abs, signum, (*), (+), (-)))
> import System.Environment (getArgs)
> import Control.Monad (replicateM_)
> import NofibUtils (hash)

> type ContFrac = [Integer]

Compute the decimal representation of e progressively.

A continued fraction expansion for e is

[2,1,2,1,1,4,1,1,6,1,...]

> eContFrac :: ContFrac
> eContFrac = 2:aux 2 where aux n = 1:n:1:aux (n+2)

We need a general function that applies an arbitrary linear fractional
transformation to a legal continued fraction, represented as a list of
positive integers.  The complicated guard is to see if we can output a
digit regardless of what the input is; i.e., to see if the interval
[1,infinity) is mapped into [k,k+1) for some k.

> -- ratTrans (a,b,c,d) x: compute (a + bx)/(c+dx) as a continued fraction
> ratTrans :: (Integer,Integer,Integer,Integer) -> ContFrac -> ContFrac
> -- Output a digit if we can
> ratTrans (a,b,c,d) xs |
>   ((signum c == signum d) || (abs c < abs d)) && -- No pole in range
>   (c+d)*q <= a+b && (c+d)*q + (c+d) > a+b       -- Next digit is determined
>      = q:ratTrans (c,d,a-q*c,b-q*d) xs
>   where q = b `div` d
> ratTrans (a,b,c,d) (x:xs) = ratTrans (b,a+x*b,d,c+x*d) xs
> ratTrans _ _ = error "ratTrans: unexpected arguments"

Finally, we convert a continued fraction to digits by repeatedly multiplying by 10.

> takeDigits :: Int -> ContFrac -> [Integer]
> takeDigits 0 _ = []
> takeDigits n (x:xs) = x:takeDigits (n-1) (ratTrans (10,0,0,1) xs)
> takeDigits _ _ = error "takeDigits: unexpected arguments"

> e :: Int -> [Integer]
> e n = takeDigits n eContFrac

> main = replicateM_ 100 $ do
>       [digits] <- getArgs
>       print (hash (show (e (read digits))))
