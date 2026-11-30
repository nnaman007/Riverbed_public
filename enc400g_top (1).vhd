-- =============================================================================
-- enc400g_top.vhd   (TEST VERSION: 400GE-8 + 100GE-4 in F-Tile 12C)
--   p0 = 400GE-8 hard IP (eth400g), 8 lanes, refclk_12c, system PLL #0 (830.078125 MHz)
--   p2 = 100GE-4 hard IP (eth100g), 4 lanes, refclk_100g, system PLL #1 (805.6640625 MHz)
--   Port 13A (p1) is removed for this test.
-- Purpose: let the Quartus Fitter decide whether both fit in one F-Tile.
-- CHECK against the generated *_inst.vhd files: the eth100g datapath widths
-- (256 bit, 4 segments) and the ftile_refclk port names are my best estimate.
-- =============================================================================

library ieee;
use ieee.std_logic_1164.all;

entity tile12c is
    port (
        refclk_400     : in  std_logic;
        refclk_100     : in  std_logic;
        mgmt_clk       : in  std_logic;
        rst_n          : in  std_logic;
        p0_tx_p        : out std_logic_vector(7 downto 0);
        p0_tx_n        : out std_logic_vector(7 downto 0);
        p0_rx_p        : in  std_logic_vector(7 downto 0);
        p0_rx_n        : in  std_logic_vector(7 downto 0);
        p2_tx_p        : out std_logic_vector(3 downto 0);
        p2_tx_n        : out std_logic_vector(3 downto 0);
        p2_rx_p        : in  std_logic_vector(3 downto 0);
        p2_rx_n        : in  std_logic_vector(3 downto 0);
        p0_pcs_ready   : out std_logic;
        p2_pcs_ready   : out std_logic;
        p0_pll_locked  : out std_logic;
        p2_pll_locked  : out std_logic
    );
end entity tile12c;

architecture rtl of tile12c is

    component ftile_refclk is
        port (
            out_systempll_synthlock_0 : out std_logic;
            out_systempll_synthlock_1 : out std_logic;
            out_systempll_clk_0       : out std_logic;
            out_systempll_clk_1       : out std_logic;
            out_refclk_fgt_0          : out std_logic;
            out_refclk_fgt_1          : out std_logic;
            in_refclk_fgt_0           : in  std_logic;
            in_refclk_fgt_1           : in  std_logic;
            disable_refclk_monitor_0  : in  std_logic;
            disable_refclk_monitor_1  : in  std_logic
        );
    end component ftile_refclk;

    component eth400g is
        port (
            o_clk_pll                    : out std_logic;
            i_reconfig_clk               : in  std_logic;
            i_reconfig_reset             : in  std_logic;
            o_sys_pll_locked             : out std_logic;
            o_tx_serial                  : out std_logic_vector(7 downto 0);
            i_rx_serial                  : in  std_logic_vector(7 downto 0);
            o_tx_serial_n                : out std_logic_vector(7 downto 0);
            i_rx_serial_n                : in  std_logic_vector(7 downto 0);
            i_clk_ref                    : in  std_logic;
            i_clk_sys                    : in  std_logic;
            i_reconfig_eth_addr          : in  std_logic_vector(13 downto 0);
            i_reconfig_eth_byteenable    : in  std_logic_vector(3 downto 0);
            o_reconfig_eth_readdata_valid: out std_logic;
            i_reconfig_eth_read          : in  std_logic;
            i_reconfig_eth_write         : in  std_logic;
            o_reconfig_eth_readdata      : out std_logic_vector(31 downto 0);
            i_reconfig_eth_writedata     : in  std_logic_vector(31 downto 0);
            o_reconfig_eth_waitrequest   : out std_logic;
            i_clk_tx                     : in  std_logic;
            i_clk_rx                     : in  std_logic;
            i_rst_n                      : in  std_logic;
            i_tx_rst_n                   : in  std_logic;
            i_rx_rst_n                   : in  std_logic;
            o_rst_ack_n                  : out std_logic;
            o_tx_rst_ack_n               : out std_logic;
            o_rx_rst_ack_n               : out std_logic;
            o_cdr_lock                   : out std_logic;
            o_tx_pll_locked              : out std_logic;
            o_tx_lanes_stable            : out std_logic;
            o_rx_pcs_ready               : out std_logic;
            o_clk_tx_div                 : out std_logic;
            o_clk_rec_div64              : out std_logic;
            o_clk_rec_div                : out std_logic;
            o_rx_block_lock              : out std_logic;
            o_rx_am_lock                 : out std_logic;
            o_local_fault_status         : out std_logic;
            o_remote_fault_status        : out std_logic;
            i_stats_snapshot             : in  std_logic;
            o_rx_hi_ber                  : out std_logic;
            o_rx_pcs_fully_aligned       : out std_logic;
            i_tx_mac_data                : in  std_logic_vector(1023 downto 0);
            i_tx_mac_valid               : in  std_logic;
            i_tx_mac_inframe             : in  std_logic_vector(15 downto 0);
            i_tx_mac_eop_empty           : in  std_logic_vector(47 downto 0);
            o_tx_mac_ready               : out std_logic;
            i_tx_mac_error               : in  std_logic_vector(15 downto 0);
            i_tx_mac_skip_crc            : in  std_logic_vector(15 downto 0);
            o_rx_mac_data                : out std_logic_vector(1023 downto 0);
            o_rx_mac_valid               : out std_logic;
            o_rx_mac_inframe             : out std_logic_vector(15 downto 0);
            o_rx_mac_eop_empty           : out std_logic_vector(47 downto 0);
            o_rx_mac_fcs_error           : out std_logic_vector(15 downto 0);
            o_rx_mac_error               : out std_logic_vector(31 downto 0);
            o_rx_mac_status              : out std_logic_vector(47 downto 0);
            i_tx_pause                   : in  std_logic;
            o_rx_pause                   : out std_logic;
            i_reconfig_xcvr0_addr          : in  std_logic_vector(17 downto 0);
            i_reconfig_xcvr0_byteenable    : in  std_logic_vector(3 downto 0);
            o_reconfig_xcvr0_readdata_valid: out std_logic;
            i_reconfig_xcvr0_read          : in  std_logic;
            i_reconfig_xcvr0_write         : in  std_logic;
            o_reconfig_xcvr0_readdata      : out std_logic_vector(31 downto 0);
            i_reconfig_xcvr0_writedata     : in  std_logic_vector(31 downto 0);
            o_reconfig_xcvr0_waitrequest   : out std_logic;
            i_reconfig_xcvr1_addr          : in  std_logic_vector(17 downto 0);
            i_reconfig_xcvr1_byteenable    : in  std_logic_vector(3 downto 0);
            o_reconfig_xcvr1_readdata_valid: out std_logic;
            i_reconfig_xcvr1_read          : in  std_logic;
            i_reconfig_xcvr1_write         : in  std_logic;
            o_reconfig_xcvr1_readdata      : out std_logic_vector(31 downto 0);
            i_reconfig_xcvr1_writedata     : in  std_logic_vector(31 downto 0);
            o_reconfig_xcvr1_waitrequest   : out std_logic;
            i_reconfig_xcvr2_addr          : in  std_logic_vector(17 downto 0);
            i_reconfig_xcvr2_byteenable    : in  std_logic_vector(3 downto 0);
            o_reconfig_xcvr2_readdata_valid: out std_logic;
            i_reconfig_xcvr2_read          : in  std_logic;
            i_reconfig_xcvr2_write         : in  std_logic;
            o_reconfig_xcvr2_readdata      : out std_logic_vector(31 downto 0);
            i_reconfig_xcvr2_writedata     : in  std_logic_vector(31 downto 0);
            o_reconfig_xcvr2_waitrequest   : out std_logic;
            i_reconfig_xcvr3_addr          : in  std_logic_vector(17 downto 0);
            i_reconfig_xcvr3_byteenable    : in  std_logic_vector(3 downto 0);
            o_reconfig_xcvr3_readdata_valid: out std_logic;
            i_reconfig_xcvr3_read          : in  std_logic;
            i_reconfig_xcvr3_write         : in  std_logic;
            o_reconfig_xcvr3_readdata      : out std_logic_vector(31 downto 0);
            i_reconfig_xcvr3_writedata     : in  std_logic_vector(31 downto 0);
            o_reconfig_xcvr3_waitrequest   : out std_logic;
            i_reconfig_xcvr4_addr          : in  std_logic_vector(17 downto 0);
            i_reconfig_xcvr4_byteenable    : in  std_logic_vector(3 downto 0);
            o_reconfig_xcvr4_readdata_valid: out std_logic;
            i_reconfig_xcvr4_read          : in  std_logic;
            i_reconfig_xcvr4_write         : in  std_logic;
            o_reconfig_xcvr4_readdata      : out std_logic_vector(31 downto 0);
            i_reconfig_xcvr4_writedata     : in  std_logic_vector(31 downto 0);
            o_reconfig_xcvr4_waitrequest   : out std_logic;
            i_reconfig_xcvr5_addr          : in  std_logic_vector(17 downto 0);
            i_reconfig_xcvr5_byteenable    : in  std_logic_vector(3 downto 0);
            o_reconfig_xcvr5_readdata_valid: out std_logic;
            i_reconfig_xcvr5_read          : in  std_logic;
            i_reconfig_xcvr5_write         : in  std_logic;
            o_reconfig_xcvr5_readdata      : out std_logic_vector(31 downto 0);
            i_reconfig_xcvr5_writedata     : in  std_logic_vector(31 downto 0);
            o_reconfig_xcvr5_waitrequest   : out std_logic;
            i_reconfig_xcvr6_addr          : in  std_logic_vector(17 downto 0);
            i_reconfig_xcvr6_byteenable    : in  std_logic_vector(3 downto 0);
            o_reconfig_xcvr6_readdata_valid: out std_logic;
            i_reconfig_xcvr6_read          : in  std_logic;
            i_reconfig_xcvr6_write         : in  std_logic;
            o_reconfig_xcvr6_readdata      : out std_logic_vector(31 downto 0);
            i_reconfig_xcvr6_writedata     : in  std_logic_vector(31 downto 0);
            o_reconfig_xcvr6_waitrequest   : out std_logic;
            i_reconfig_xcvr7_addr          : in  std_logic_vector(17 downto 0);
            i_reconfig_xcvr7_byteenable    : in  std_logic_vector(3 downto 0);
            o_reconfig_xcvr7_readdata_valid: out std_logic;
            i_reconfig_xcvr7_read          : in  std_logic;
            i_reconfig_xcvr7_write         : in  std_logic;
            o_reconfig_xcvr7_readdata      : out std_logic_vector(31 downto 0);
            i_reconfig_xcvr7_writedata     : in  std_logic_vector(31 downto 0);
            o_reconfig_xcvr7_waitrequest   : out std_logic;
            i_clk_pll                    : in  std_logic
        );
    end component eth400g;

    component eth100g is
        port (
            o_clk_pll                    : out std_logic;
            i_reconfig_clk               : in  std_logic;
            i_reconfig_reset             : in  std_logic;
            o_sys_pll_locked             : out std_logic;
            o_tx_serial                  : out std_logic_vector(3 downto 0);
            i_rx_serial                  : in  std_logic_vector(3 downto 0);
            o_tx_serial_n                : out std_logic_vector(3 downto 0);
            i_rx_serial_n                : in  std_logic_vector(3 downto 0);
            i_clk_ref                    : in  std_logic;
            i_clk_sys                    : in  std_logic;
            i_reconfig_eth_addr          : in  std_logic_vector(13 downto 0);
            i_reconfig_eth_byteenable    : in  std_logic_vector(3 downto 0);
            o_reconfig_eth_readdata_valid: out std_logic;
            i_reconfig_eth_read          : in  std_logic;
            i_reconfig_eth_write         : in  std_logic;
            o_reconfig_eth_readdata      : out std_logic_vector(31 downto 0);
            i_reconfig_eth_writedata     : in  std_logic_vector(31 downto 0);
            o_reconfig_eth_waitrequest   : out std_logic;
            i_clk_tx                     : in  std_logic;
            i_clk_rx                     : in  std_logic;
            i_rst_n                      : in  std_logic;
            i_tx_rst_n                   : in  std_logic;
            i_rx_rst_n                   : in  std_logic;
            o_rst_ack_n                  : out std_logic;
            o_tx_rst_ack_n               : out std_logic;
            o_rx_rst_ack_n               : out std_logic;
            o_cdr_lock                   : out std_logic;
            o_tx_pll_locked              : out std_logic;
            o_tx_lanes_stable            : out std_logic;
            o_rx_pcs_ready               : out std_logic;
            o_clk_tx_div                 : out std_logic;
            o_clk_rec_div64              : out std_logic;
            o_clk_rec_div                : out std_logic;
            o_rx_block_lock              : out std_logic;
            o_rx_am_lock                 : out std_logic;
            o_local_fault_status         : out std_logic;
            o_remote_fault_status        : out std_logic;
            i_stats_snapshot             : in  std_logic;
            o_rx_hi_ber                  : out std_logic;
            o_rx_pcs_fully_aligned       : out std_logic;
            i_tx_mac_data                : in  std_logic_vector(255 downto 0);
            i_tx_mac_valid               : in  std_logic;
            i_tx_mac_inframe             : in  std_logic_vector(3 downto 0);
            i_tx_mac_eop_empty           : in  std_logic_vector(11 downto 0);
            o_tx_mac_ready               : out std_logic;
            i_tx_mac_error               : in  std_logic_vector(3 downto 0);
            i_tx_mac_skip_crc            : in  std_logic_vector(3 downto 0);
            o_rx_mac_data                : out std_logic_vector(255 downto 0);
            o_rx_mac_valid               : out std_logic;
            o_rx_mac_inframe             : out std_logic_vector(3 downto 0);
            o_rx_mac_eop_empty           : out std_logic_vector(11 downto 0);
            o_rx_mac_fcs_error           : out std_logic_vector(3 downto 0);
            o_rx_mac_error               : out std_logic_vector(7 downto 0);
            o_rx_mac_status              : out std_logic_vector(11 downto 0);
            i_tx_pause                   : in  std_logic;
            o_rx_pause                   : out std_logic;
            i_reconfig_xcvr0_addr          : in  std_logic_vector(17 downto 0);
            i_reconfig_xcvr0_byteenable    : in  std_logic_vector(3 downto 0);
            o_reconfig_xcvr0_readdata_valid: out std_logic;
            i_reconfig_xcvr0_read          : in  std_logic;
            i_reconfig_xcvr0_write         : in  std_logic;
            o_reconfig_xcvr0_readdata      : out std_logic_vector(31 downto 0);
            i_reconfig_xcvr0_writedata     : in  std_logic_vector(31 downto 0);
            o_reconfig_xcvr0_waitrequest   : out std_logic;
            i_reconfig_xcvr1_addr          : in  std_logic_vector(17 downto 0);
            i_reconfig_xcvr1_byteenable    : in  std_logic_vector(3 downto 0);
            o_reconfig_xcvr1_readdata_valid: out std_logic;
            i_reconfig_xcvr1_read          : in  std_logic;
            i_reconfig_xcvr1_write         : in  std_logic;
            o_reconfig_xcvr1_readdata      : out std_logic_vector(31 downto 0);
            i_reconfig_xcvr1_writedata     : in  std_logic_vector(31 downto 0);
            o_reconfig_xcvr1_waitrequest   : out std_logic;
            i_reconfig_xcvr2_addr          : in  std_logic_vector(17 downto 0);
            i_reconfig_xcvr2_byteenable    : in  std_logic_vector(3 downto 0);
            o_reconfig_xcvr2_readdata_valid: out std_logic;
            i_reconfig_xcvr2_read          : in  std_logic;
            i_reconfig_xcvr2_write         : in  std_logic;
            o_reconfig_xcvr2_readdata      : out std_logic_vector(31 downto 0);
            i_reconfig_xcvr2_writedata     : in  std_logic_vector(31 downto 0);
            o_reconfig_xcvr2_waitrequest   : out std_logic;
            i_reconfig_xcvr3_addr          : in  std_logic_vector(17 downto 0);
            i_reconfig_xcvr3_byteenable    : in  std_logic_vector(3 downto 0);
            o_reconfig_xcvr3_readdata_valid: out std_logic;
            i_reconfig_xcvr3_read          : in  std_logic;
            i_reconfig_xcvr3_write         : in  std_logic;
            o_reconfig_xcvr3_readdata      : out std_logic_vector(31 downto 0);
            i_reconfig_xcvr3_writedata     : in  std_logic_vector(31 downto 0);
            o_reconfig_xcvr3_waitrequest   : out std_logic;
            i_clk_pll                    : in  std_logic
        );
    end component eth100g;

    signal clk_ref400, clk_ref100 : std_logic;
    signal clk_sys400, clk_sys100 : std_logic;
    signal clk_pll400, clk_pll100 : std_logic;
    signal rst                    : std_logic;

begin

    rst <= not rst_n;

    u_refclk : component ftile_refclk
        port map (
            out_systempll_synthlock_0 => open,
            out_systempll_synthlock_1 => open,
            out_systempll_clk_0       => clk_sys400,
            out_systempll_clk_1       => clk_sys100,
            out_refclk_fgt_0          => clk_ref400,
            out_refclk_fgt_1          => clk_ref100,
            in_refclk_fgt_0           => refclk_400,
            in_refclk_fgt_1           => refclk_100,
            disable_refclk_monitor_0  => '0',
            disable_refclk_monitor_1  => '0'
        );

    u_eth400 : component eth400g
        port map (
            o_clk_pll                    => clk_pll400,
            i_reconfig_clk               => mgmt_clk,
            i_reconfig_reset             => rst,
            o_sys_pll_locked             => p0_pll_locked,
            i_clk_ref                    => clk_ref400,
            i_clk_sys                    => clk_sys400,
            i_clk_tx                     => clk_pll400,
            i_clk_rx                     => clk_pll400,
            i_clk_pll                    => clk_pll400,
            i_rst_n                      => rst_n,
            i_tx_rst_n                   => rst_n,
            i_rx_rst_n                   => rst_n,
            o_rst_ack_n                  => open,
            o_tx_rst_ack_n               => open,
            o_rx_rst_ack_n               => open,
            o_tx_serial                  => p0_tx_p,
            o_tx_serial_n                => p0_tx_n,
            i_rx_serial                  => p0_rx_p,
            i_rx_serial_n                => p0_rx_n,
            i_reconfig_eth_addr          => (others => '0'),
            i_reconfig_eth_byteenable    => (others => '0'),
            o_reconfig_eth_readdata_valid=> open,
            i_reconfig_eth_read          => '0',
            i_reconfig_eth_write         => '0',
            o_reconfig_eth_readdata      => open,
            i_reconfig_eth_writedata     => (others => '0'),
            o_reconfig_eth_waitrequest   => open,
            o_cdr_lock                   => open,
            o_tx_pll_locked              => open,
            o_tx_lanes_stable            => open,
            o_rx_pcs_ready               => p0_pcs_ready,
            o_clk_tx_div                 => open,
            o_clk_rec_div64              => open,
            o_clk_rec_div                => open,
            o_rx_block_lock              => open,
            o_rx_am_lock                 => open,
            o_local_fault_status         => open,
            o_remote_fault_status        => open,
            i_stats_snapshot             => '0',
            o_rx_hi_ber                  => open,
            o_rx_pcs_fully_aligned       => open,
            i_tx_mac_data                => (others => '0'),
            i_tx_mac_valid               => '0',
            i_tx_mac_inframe             => (others => '0'),
            i_tx_mac_eop_empty           => (others => '0'),
            o_tx_mac_ready               => open,
            i_tx_mac_error               => (others => '0'),
            i_tx_mac_skip_crc            => (others => '0'),
            o_rx_mac_data                => open,
            o_rx_mac_valid               => open,
            o_rx_mac_inframe             => open,
            o_rx_mac_eop_empty           => open,
            o_rx_mac_fcs_error           => open,
            o_rx_mac_error               => open,
            o_rx_mac_status              => open,
            i_tx_pause                   => '0',
            o_rx_pause                   => open,
            i_reconfig_xcvr0_addr           => (others => '0'),
            i_reconfig_xcvr0_byteenable     => (others => '0'),
            o_reconfig_xcvr0_readdata_valid => open,
            i_reconfig_xcvr0_read           => '0',
            i_reconfig_xcvr0_write          => '0',
            o_reconfig_xcvr0_readdata       => open,
            i_reconfig_xcvr0_writedata      => (others => '0'),
            o_reconfig_xcvr0_waitrequest    => open,
            i_reconfig_xcvr1_addr           => (others => '0'),
            i_reconfig_xcvr1_byteenable     => (others => '0'),
            o_reconfig_xcvr1_readdata_valid => open,
            i_reconfig_xcvr1_read           => '0',
            i_reconfig_xcvr1_write          => '0',
            o_reconfig_xcvr1_readdata       => open,
            i_reconfig_xcvr1_writedata      => (others => '0'),
            o_reconfig_xcvr1_waitrequest    => open,
            i_reconfig_xcvr2_addr           => (others => '0'),
            i_reconfig_xcvr2_byteenable     => (others => '0'),
            o_reconfig_xcvr2_readdata_valid => open,
            i_reconfig_xcvr2_read           => '0',
            i_reconfig_xcvr2_write          => '0',
            o_reconfig_xcvr2_readdata       => open,
            i_reconfig_xcvr2_writedata      => (others => '0'),
            o_reconfig_xcvr2_waitrequest    => open,
            i_reconfig_xcvr3_addr           => (others => '0'),
            i_reconfig_xcvr3_byteenable     => (others => '0'),
            o_reconfig_xcvr3_readdata_valid => open,
            i_reconfig_xcvr3_read           => '0',
            i_reconfig_xcvr3_write          => '0',
            o_reconfig_xcvr3_readdata       => open,
            i_reconfig_xcvr3_writedata      => (others => '0'),
            o_reconfig_xcvr3_waitrequest    => open,
            i_reconfig_xcvr4_addr           => (others => '0'),
            i_reconfig_xcvr4_byteenable     => (others => '0'),
            o_reconfig_xcvr4_readdata_valid => open,
            i_reconfig_xcvr4_read           => '0',
            i_reconfig_xcvr4_write          => '0',
            o_reconfig_xcvr4_readdata       => open,
            i_reconfig_xcvr4_writedata      => (others => '0'),
            o_reconfig_xcvr4_waitrequest    => open,
            i_reconfig_xcvr5_addr           => (others => '0'),
            i_reconfig_xcvr5_byteenable     => (others => '0'),
            o_reconfig_xcvr5_readdata_valid => open,
            i_reconfig_xcvr5_read           => '0',
            i_reconfig_xcvr5_write          => '0',
            o_reconfig_xcvr5_readdata       => open,
            i_reconfig_xcvr5_writedata      => (others => '0'),
            o_reconfig_xcvr5_waitrequest    => open,
            i_reconfig_xcvr6_addr           => (others => '0'),
            i_reconfig_xcvr6_byteenable     => (others => '0'),
            o_reconfig_xcvr6_readdata_valid => open,
            i_reconfig_xcvr6_read           => '0',
            i_reconfig_xcvr6_write          => '0',
            o_reconfig_xcvr6_readdata       => open,
            i_reconfig_xcvr6_writedata      => (others => '0'),
            o_reconfig_xcvr6_waitrequest    => open,
            i_reconfig_xcvr7_addr           => (others => '0'),
            i_reconfig_xcvr7_byteenable     => (others => '0'),
            o_reconfig_xcvr7_readdata_valid => open,
            i_reconfig_xcvr7_read           => '0',
            i_reconfig_xcvr7_write          => '0',
            o_reconfig_xcvr7_readdata       => open,
            i_reconfig_xcvr7_writedata      => (others => '0'),
            o_reconfig_xcvr7_waitrequest    => open
        );

    u_eth100 : component eth100g
        port map (
            o_clk_pll                    => clk_pll100,
            i_reconfig_clk               => mgmt_clk,
            i_reconfig_reset             => rst,
            o_sys_pll_locked             => p2_pll_locked,
            i_clk_ref                    => clk_ref100,
            i_clk_sys                    => clk_sys100,
            i_clk_tx                     => clk_pll100,
            i_clk_rx                     => clk_pll100,
            i_clk_pll                    => clk_pll100,
            i_rst_n                      => rst_n,
            i_tx_rst_n                   => rst_n,
            i_rx_rst_n                   => rst_n,
            o_rst_ack_n                  => open,
            o_tx_rst_ack_n               => open,
            o_rx_rst_ack_n               => open,
            o_tx_serial                  => p2_tx_p,
            o_tx_serial_n                => p2_tx_n,
            i_rx_serial                  => p2_rx_p,
            i_rx_serial_n                => p2_rx_n,
            i_reconfig_eth_addr          => (others => '0'),
            i_reconfig_eth_byteenable    => (others => '0'),
            o_reconfig_eth_readdata_valid=> open,
            i_reconfig_eth_read          => '0',
            i_reconfig_eth_write         => '0',
            o_reconfig_eth_readdata      => open,
            i_reconfig_eth_writedata     => (others => '0'),
            o_reconfig_eth_waitrequest   => open,
            o_cdr_lock                   => open,
            o_tx_pll_locked              => open,
            o_tx_lanes_stable            => open,
            o_rx_pcs_ready               => p2_pcs_ready,
            o_clk_tx_div                 => open,
            o_clk_rec_div64              => open,
            o_clk_rec_div                => open,
            o_rx_block_lock              => open,
            o_rx_am_lock                 => open,
            o_local_fault_status         => open,
            o_remote_fault_status        => open,
            i_stats_snapshot             => '0',
            o_rx_hi_ber                  => open,
            o_rx_pcs_fully_aligned       => open,
            i_tx_mac_data                => (others => '0'),
            i_tx_mac_valid               => '0',
            i_tx_mac_inframe             => (others => '0'),
            i_tx_mac_eop_empty           => (others => '0'),
            o_tx_mac_ready               => open,
            i_tx_mac_error               => (others => '0'),
            i_tx_mac_skip_crc            => (others => '0'),
            o_rx_mac_data                => open,
            o_rx_mac_valid               => open,
            o_rx_mac_inframe             => open,
            o_rx_mac_eop_empty           => open,
            o_rx_mac_fcs_error           => open,
            o_rx_mac_error               => open,
            o_rx_mac_status              => open,
            i_tx_pause                   => '0',
            o_rx_pause                   => open,
            i_reconfig_xcvr0_addr           => (others => '0'),
            i_reconfig_xcvr0_byteenable     => (others => '0'),
            o_reconfig_xcvr0_readdata_valid => open,
            i_reconfig_xcvr0_read           => '0',
            i_reconfig_xcvr0_write          => '0',
            o_reconfig_xcvr0_readdata       => open,
            i_reconfig_xcvr0_writedata      => (others => '0'),
            o_reconfig_xcvr0_waitrequest    => open,
            i_reconfig_xcvr1_addr           => (others => '0'),
            i_reconfig_xcvr1_byteenable     => (others => '0'),
            o_reconfig_xcvr1_readdata_valid => open,
            i_reconfig_xcvr1_read           => '0',
            i_reconfig_xcvr1_write          => '0',
            o_reconfig_xcvr1_readdata       => open,
            i_reconfig_xcvr1_writedata      => (others => '0'),
            o_reconfig_xcvr1_waitrequest    => open,
            i_reconfig_xcvr2_addr           => (others => '0'),
            i_reconfig_xcvr2_byteenable     => (others => '0'),
            o_reconfig_xcvr2_readdata_valid => open,
            i_reconfig_xcvr2_read           => '0',
            i_reconfig_xcvr2_write          => '0',
            o_reconfig_xcvr2_readdata       => open,
            i_reconfig_xcvr2_writedata      => (others => '0'),
            o_reconfig_xcvr2_waitrequest    => open,
            i_reconfig_xcvr3_addr           => (others => '0'),
            i_reconfig_xcvr3_byteenable     => (others => '0'),
            o_reconfig_xcvr3_readdata_valid => open,
            i_reconfig_xcvr3_read           => '0',
            i_reconfig_xcvr3_write          => '0',
            o_reconfig_xcvr3_readdata       => open,
            i_reconfig_xcvr3_writedata      => (others => '0'),
            o_reconfig_xcvr3_waitrequest    => open
        );

end architecture rtl;


-- -----------------------------------------------------------------------------
-- enc400g_top
-- -----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity enc400g_top is
    port (
        -- 156.25 MHz F-Tile reference clocks (Si5391)
        refclk_12c       : in    std_logic;
        -- 156.25 MHz reference clock for the 100G port (F-Tile 12C, Refclk_FGT_2)
        refclk_100g      : in    std_logic;
        -- 100 MHz management clock (bank 3A)
        clk_100m         : in    std_logic;
        -- 400G port 0 : F-Tile 12C (400GE-8)
        p0_tx_p          : out   std_logic_vector(7 downto 0);
        p0_tx_n          : out   std_logic_vector(7 downto 0);
        p0_rx_p          : in    std_logic_vector(7 downto 0);
        p0_rx_n          : in    std_logic_vector(7 downto 0);
        -- 100G port : F-Tile 12C, Quad1
        p2_tx_p          : out   std_logic_vector(3 downto 0);
        p2_tx_n          : out   std_logic_vector(3 downto 0);
        p2_rx_p          : in    std_logic_vector(3 downto 0);
        p2_rx_n          : in    std_logic_vector(3 downto 0);
        -- QSFP-DD 0 sideband (1.2 V GPIO, via level shifters)
        qsfp0_modsel_n   : out   std_logic;
        qsfp0_reset_n    : out   std_logic;
        qsfp0_lpmode     : out   std_logic;
        qsfp0_modprs_n   : in    std_logic;
        qsfp0_int_n      : in    std_logic;
        qsfp0_scl        : inout std_logic;
        qsfp0_sda        : inout std_logic;
        -- QSFP-DD 1 sideband
        qsfp1_modsel_n   : out   std_logic;
        qsfp1_reset_n    : out   std_logic;
        qsfp1_lpmode     : out   std_logic;
        qsfp1_modprs_n   : in    std_logic;
        qsfp1_int_n      : in    std_logic;
        qsfp1_scl        : inout std_logic;
        qsfp1_sda        : inout std_logic;
        -- MAX10 link
        max10_fpga_rst_n : in    std_logic;
        fpga_ready       : out   std_logic;
        -- Si5391 status
        si5391_lol_n     : in    std_logic;
        -- LEDs
        led              : out   std_logic_vector(3 downto 0)
    );
end entity enc400g_top;

architecture rtl of enc400g_top is

    component rst_release is
        port (
            ninit_done : out std_logic
        );
    end component rst_release;

    component mgmt_pll is
        port (
            refclk   : in  std_logic;
            locked   : out std_logic;
            rst      : in  std_logic;
            outclk_0 : out std_logic
        );
    end component mgmt_pll;

    signal ninit_done   : std_logic;
    signal mgmt_clk     : std_logic;
    signal mgmt_locked  : std_logic;
    signal rst_async_n  : std_logic;
    signal rst_sync     : std_logic_vector(2 downto 0) := (others => '0');
    signal sys_rst_n    : std_logic;

    signal p0_pcs_ready : std_logic;
    signal p2_pcs_ready : std_logic;
    signal p0_pll_lock  : std_logic;
    signal p2_pll_lock  : std_logic;

    signal sb_q         : std_logic_vector(8 downto 0) := (others => '0');
    signal sb_xor       : std_logic;

begin

    -- Configuration done ('0' = device in user mode)
    u_rst_release : component rst_release
        port map (
            ninit_done => ninit_done
        );

    -- 100 MHz management / reconfig clock
    u_mgmt_pll : component mgmt_pll
        port map (
            refclk   => clk_100m,
            locked   => mgmt_locked,
            rst      => ninit_done,
            outclk_0 => mgmt_clk
        );

    -- Reset: asserted asynchronously, released synchronously on mgmt_clk
    rst_async_n <= (not ninit_done) and mgmt_locked and max10_fpga_rst_n;

    p_rst_sync : process (mgmt_clk, rst_async_n)
    begin
        if rst_async_n = '0' then
            rst_sync <= (others => '0');
        elsif rising_edge(mgmt_clk) then
            rst_sync <= rst_sync(1 downto 0) & '1';
        end if;
    end process p_rst_sync;

    sys_rst_n <= rst_sync(2);

    -- F-Tile 12C : 400GE-8 + 100GE-4
    u_tile12c : entity work.tile12c
        port map (
            refclk_400    => refclk_12c,
            refclk_100    => refclk_100g,
            mgmt_clk      => mgmt_clk,
            rst_n         => sys_rst_n,
            p0_tx_p       => p0_tx_p,
            p0_tx_n       => p0_tx_n,
            p0_rx_p       => p0_rx_p,
            p0_rx_n       => p0_rx_n,
            p2_tx_p       => p2_tx_p,
            p2_tx_n       => p2_tx_n,
            p2_rx_p       => p2_rx_p,
            p2_rx_n       => p2_rx_n,
            p0_pcs_ready  => p0_pcs_ready,
            p2_pcs_ready  => p2_pcs_ready,
            p0_pll_locked => p0_pll_lock,
            p2_pll_locked => p2_pll_lock
        );

    -- QSFP-DD control outputs (placeholder values)
    qsfp0_modsel_n <= '0';
    qsfp0_lpmode   <= '0';
    qsfp0_reset_n  <= sys_rst_n;
    qsfp0_scl      <= 'Z';
    qsfp0_sda      <= 'Z';

    qsfp1_modsel_n <= '0';
    qsfp1_lpmode   <= '0';
    qsfp1_reset_n  <= sys_rst_n;
    qsfp1_scl      <= 'Z';
    qsfp1_sda      <= 'Z';

    -- Read every input so Quartus keeps its pin
    p_sideband : process (mgmt_clk)
    begin
        if rising_edge(mgmt_clk) then
            sb_q <= qsfp0_modprs_n & qsfp0_int_n & qsfp0_scl & qsfp0_sda &
                    qsfp1_modprs_n & qsfp1_int_n & qsfp1_scl & qsfp1_sda &
                    si5391_lol_n;
        end if;
    end process p_sideband;

    sb_xor <= sb_q(0) xor sb_q(1) xor sb_q(2) xor sb_q(3) xor sb_q(4) xor
              sb_q(5) xor sb_q(6) xor sb_q(7) xor sb_q(8);

    -- Status outputs
    led(0)     <= p0_pcs_ready;
    led(1)     <= p2_pcs_ready;
    led(2)     <= p0_pll_lock and p2_pll_lock and mgmt_locked;
    led(3)     <= sb_xor;
    fpga_ready <= sys_rst_n;

end architecture rtl;
