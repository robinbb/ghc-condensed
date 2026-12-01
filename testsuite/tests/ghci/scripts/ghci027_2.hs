-- Test for #1617
module T1617 where
--import Control.Monad (mplus)
import qualified Control.Monad (mplus)
_u = Control.Monad.mplus  -- an unused import is an error
