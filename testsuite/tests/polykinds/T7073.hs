
module T7073 where

import Prelude

class Foo a where
   type Bar a
   type Bar _ = Int

