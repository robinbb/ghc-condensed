-- Package p depends on base and re-exports what its users need.
module P (module Prelude) where
import Prelude
