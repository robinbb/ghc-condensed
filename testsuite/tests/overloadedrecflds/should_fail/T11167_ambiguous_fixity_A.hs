module T11167_ambiguous_fixity_A where
import Data.Int (Int)
data A = MkA { foo :: Int -> Int }
data C = MkC { foo :: Int -> Int }
infixr 3 `foo`
