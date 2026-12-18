Compute digits of e
Due to John Hughes, Aug 2001

> module Main where
> import Prelude (error, maybe)
> import Prelude (fromInteger)
> import Data.List (concat, iterate, map, take, (++))
> import Data.Bool (otherwise)
> import Data.Function (($), (.))
> import Data.Eq (Eq((==)))
> import Data.Int (Int)
> import Data.String (String)
> import Text.Read (read)
> import Text.Show (Show(show))
> import System.IO (print)
> import Prelude (Integral(div, mod), Num((*), (+)))
> import System.Environment
> import Control.Monad
> import NofibUtils
> import qualified Data.List.NonEmpty as NE

Here's a way to compute all the digits of e. We use the series

   e = 2  +  1  +  1  +  1  +  ...
             --    --    --
             2!    3!    4!

which we can think of as representing e as 2.11111... in a strange
number system with a varying base. In this number system, the fraction
0.abcd... represents

             a  +  b  +  c  +  d  +  ...
	     --    --    --    --
	     2!    3!    4!    5!

To convert such a fraction to decimal, we multiply by 10, take the
integer part for the next digit, and continue with the fractional
part. Multiplying by 10 is easy: we just multiply each "digit" by 10,
and then propagate carries.

The hard part is knowing how far carries might propagate: since we
carry leftwards in an infinite expansion, we must be careful to avoid
needing to inspect the entire fraction in order to decide on the first
carry. But each fraction we work with is less than one, so after
multiplying by 10, it is less than 10. The "carry out" from each digit
can be at most 9, therefore. So if a carry of 9 from the next digit
would not affect the carry out from the current one, then that carry
out can be emitted immediately. Since the base soon becomes much
larger than 10, then this is likely to happen quickly. No doubt there
are much better ways than this of solving the problem, but this one
works.

> carryPropagate base (d:ds)
>   | carryguess == (d+9) `div` base
>       = carryguess : (remainder+nextcarry) : fraction
>   | otherwise
>       = (dCorrected `div` base) : (dCorrected `mod` base) : fraction
>   where carryguess = d `div` base
>         remainder = d `mod` base
>         (nextcarry, fraction) = case carryPropagate (base+1) ds of { nextcarry':fraction' -> (nextcarry', fraction'); _ -> error "nextcarry: unexpected value" }
>         dCorrected = d + nextcarry
> carryPropagate _ _ = error "carryPropagate: unexpected arguments"

> e :: Int -> String
> e n =
>     take n $
>     ("2."++) $
>     (maybe (error "tail: empty list") NE.tail . NE.nonEmpty) . concat $
>     map (show . (maybe (error "head: empty list") NE.head . NE.nonEmpty)) $
>     iterate (carryPropagate 2 . map (10*) . (maybe (error "tail: empty list") NE.tail . NE.nonEmpty)) $
>     take (2*n) $ -- an upper bound on what the pipeline might consume
>     2:[1,1..]

> main = replicateM_ 100 $ do
>       [digits] <- getArgs
>       print (hash (show (e (read digits))))
