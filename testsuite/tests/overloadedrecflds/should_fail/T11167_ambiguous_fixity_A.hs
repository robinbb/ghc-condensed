module T11167_ambiguous_fixity_A where
import Prelude
data A = MkA { foo :: Int -> Int }
data C = MkC { foo :: Int -> Int }
infixr 3 `foo`
