/**
 * Pre-Setup Script for IGP147 Payload Simulation
 *
 * IGP-147 raises limits that IGP-146 sets, and needs the SOFID-USDC DEX (51)
 * initialized. The Team Multisig initializes it before IGP-146 executes, since
 * IGP-146 removes its DEX auth, so the script does both in that order. Once
 * IGP-146 has executed on mainnet, the script is a no-op.
 */

import { JsonRpcProvider, ethers } from "ethers";

const GOVERNOR = "0x0204Cd037B2ec03605CFdFe482D8e257C765fA1B";
const PROPOSER = "0xA45f7bD6A5Ff45D31aaCE6bCD3d426D9328cea01";
const TEAM_MULTISIG = "0x4F6F977aCDD1177DCD81aB83074855EcB9C2D49e";

const PREVIOUS_PROPOSAL_ID = 146;
const PREVIOUS_PAYLOAD = "0x75F00940e2494cbCec4E828B05a05F349880F7d3";

const SOFID_USDC_DEX = "0xd1DA69Ef7640eCadaE10c4983A747c15c957beEc";
const SOFID = "0x0CB6d03B0aC88A463F67B7Ad99f9f3ec4678092E";
const USDC = "0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48";
const SOFID_HOLDER = "0xbd02c51150a4Ab6Ce97B9de2025644594F3E75B8";
const SOFID_DEX_SEED = 1_000n * 10n ** 6n;

const STATES = ["Pending", "Active", "Canceled", "Defeated", "Succeeded", "Queued", "Expired", "Executed"];

const ABI = new ethers.Interface([
  "function state(uint256) view returns (uint8)",
  "function proposals(uint256) view returns (uint256 id, address proposer, uint256 eta, uint256 startBlock, uint256 endBlock, uint256 forVotes, uint256 againstVotes, uint256 abstainVotes, bool canceled, bool executed)",
  "function queue(uint256)",
  "function execute(uint256)",
  "function toggleExecutable(bool)",
  "function transfer(address,uint256)",
  "function approve(address,uint256)",
  "function initialize((bool,uint256,bool,uint256,uint256,uint256,uint256,uint256,uint256,uint256,uint256,uint256,uint256,uint256,uint256,uint256))",
]);

async function send(
  provider: JsonRpcProvider,
  from: string,
  to: string,
  fn: string,
  args: unknown[],
  label: string,
): Promise<void> {
  const hash = await provider.send("eth_sendTransaction", [
    { from, to, data: ABI.encodeFunctionData(fn, args), value: "0x0", gas: "0x9896800", gasPrice: "0x0" },
  ]);
  const receipt = await provider.waitForTransaction(hash);
  if (!receipt || receipt.status !== 1) {
    throw new Error(`${label} reverted (${hash})`);
  }
  console.log(`[SETUP] ${label}: ${hash}`);
}

async function readGovernor(provider: JsonRpcProvider, fn: string): Promise<ethers.Result> {
  const data = ABI.encodeFunctionData(fn, [PREVIOUS_PROPOSAL_ID]);
  return ABI.decodeFunctionResult(fn, await provider.send("eth_call", [{ to: GOVERNOR, data }, "latest"]));
}

async function previousProposalState(provider: JsonRpcProvider): Promise<string> {
  return STATES[Number((await readGovernor(provider, "state"))[0])];
}

async function initializeSofidDex(provider: JsonRpcProvider): Promise<void> {
  const flags = BigInt(await provider.getStorage(SOFID_USDC_DEX, 1));
  if ((flags & 1n) === 1n) return;

  // tenderly_setErc20Balance rejects SOFID, so it is transferred from a holder.
  await send(provider, SOFID_HOLDER, SOFID, "transfer", [TEAM_MULTISIG, 10n * SOFID_DEX_SEED], "fund SOFID seed");
  await provider.send("tenderly_setErc20Balance", [USDC, TEAM_MULTISIG, ethers.toBeHex(10n * SOFID_DEX_SEED)]);
  for (const token of [SOFID, USDC]) {
    await send(provider, TEAM_MULTISIG, token, "approve", [SOFID_USDC_DEX, ethers.MaxUint256], "approve DEX 51");
  }

  const e27 = 10n ** 27n;
  await send(
    provider,
    TEAM_MULTISIG,
    SOFID_USDC_DEX,
    "initialize",
    [[true, SOFID_DEX_SEED, false, 0, e27, 100, 0, 1000, 1000, 0, 0, 86400, 0, 0, (e27 * 11n) / 10n, (e27 * 9n) / 10n]],
    "Team Multisig initializes DEX 51 smart collateral",
  );
}

async function executePreviousProposal(provider: JsonRpcProvider): Promise<void> {
  const id = PREVIOUS_PROPOSAL_ID;

  if ((await previousProposalState(provider)) === "Succeeded") {
    await send(provider, PROPOSER, GOVERNOR, "queue", [id], `IGP-${id} queue`);
  }
  const state = await previousProposalState(provider);
  if (state !== "Queued") {
    throw new Error(`IGP-${id} cannot be executed from state ${state}`);
  }

  const eta = (await readGovernor(provider, "proposals"))[2];
  const latest = await provider.getBlock("latest");
  const wait = Number(eta) - (latest?.timestamp ?? 0) + 1;
  if (wait > 0) await provider.send("evm_increaseTime", [wait]);

  await send(provider, TEAM_MULTISIG, PREVIOUS_PAYLOAD, "toggleExecutable", [true], `IGP-${id} toggleExecutable`);
  await send(provider, PROPOSER, GOVERNOR, "execute", [id], `IGP-${id} execute`);
}

export async function preSetup(provider: JsonRpcProvider, _payloadAddress?: string): Promise<void> {
  console.log("[SETUP] Running pre-setup for IGP147...");
  const state = await previousProposalState(provider);
  console.log(`[SETUP] IGP-${PREVIOUS_PROPOSAL_ID} state: ${state}`);
  if (state !== "Executed") {
    await initializeSofidDex(provider);
    await executePreviousProposal(provider);
  }
  console.log("[SETUP] Pre-setup completed successfully");
}

export default preSetup;
