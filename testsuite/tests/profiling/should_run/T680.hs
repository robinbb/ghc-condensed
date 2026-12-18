import Prelude (fromInteger, maybe, error)
import Data.List (concatMap, foldr1, (!!))
import Data.Function (($))
import Control.Monad (Monad((>>)))
import System.IO (print)
import Prelude (undefined)
import qualified Data.List.NonEmpty as NE
foo :: (() -> () -> [()] -> [()]) -> () -> [()] -> [()]
foo k1 =
  \_ xs -> concatMap ($ [maybe (error "head: empty list") NE.head (NE.nonEmpty xs)]) [bar]
 where
  bar =
    let k' = k1 undefined undefined
    in  \xs ->
          let k'' = [k' xs]
          in  (() : (foldr1 (>>) k''))

k :: () -> [()] -> [()]
k = foo (\_ -> k)

--k a = foo (\_ -> k) a

-- all the work should happen in r
r :: ()
r = k undefined [] !! 4000

main = print r
