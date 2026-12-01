-- Test for #1617
module T1617 where
import Control.Monad (mplus)
_u = mplus  -- an unused import is an error
