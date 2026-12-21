// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Vm} from "forge-std/Vm.sol";
import {console2} from "forge-std/console2.sol";

/// @title CheckLib
/// @notice What DriftCheck and LaneParityCheck share with their shell wrappers
///         (`script/governance/_check-result.sh`): the line that ends a finished run.
library CheckLib {
  Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

  /// @notice Logs `CHECK_COMPLETE mismatches=<n>`. A check script logs it last, on a
  ///         clean run and on one that found mismatches alike.
  function logComplete(
    uint256 mismatches
  ) internal pure {
    console2.log(string.concat("CHECK_COMPLETE mismatches=", vm.toString(mismatches)));
  }
}
