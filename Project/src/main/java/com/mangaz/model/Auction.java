package com.mangaz.model;

import java.math.BigDecimal;
import java.sql.Timestamp;

public class Auction {
    private int auctionId;
    private int listingId;
    private BigDecimal startingPrice;
    private BigDecimal bidIncrement;
    private BigDecimal currentPrice;
    private Integer highestBidderId;
    private String highestBidderName;
    private BigDecimal depositPercent;
    private BigDecimal currentDepositAmount;
    private Timestamp startTime;
    private Timestamp endTime;
    private String auctionStatus;
    private Integer winnerOrderId;
    private Timestamp createdAt;

    public BigDecimal getNextMinBid() {
        if (highestBidderId == null) {
            return startingPrice;
        }
        return currentPrice.add(bidIncrement);
    }

    public int getAuctionId() { return auctionId; }
    public void setAuctionId(int auctionId) { this.auctionId = auctionId; }

    public int getListingId() { return listingId; }
    public void setListingId(int listingId) { this.listingId = listingId; }

    public BigDecimal getStartingPrice() { return startingPrice; }
    public void setStartingPrice(BigDecimal startingPrice) { this.startingPrice = startingPrice; }

    public BigDecimal getBidIncrement() { return bidIncrement; }
    public void setBidIncrement(BigDecimal bidIncrement) { this.bidIncrement = bidIncrement; }

    public BigDecimal getCurrentPrice() { return currentPrice; }
    public void setCurrentPrice(BigDecimal currentPrice) { this.currentPrice = currentPrice; }

    public Integer getHighestBidderId() { return highestBidderId; }
    public void setHighestBidderId(Integer highestBidderId) { this.highestBidderId = highestBidderId; }

    public String getHighestBidderName() { return highestBidderName; }
    public void setHighestBidderName(String highestBidderName) { this.highestBidderName = highestBidderName; }

    public BigDecimal getDepositPercent() { return depositPercent; }
    public void setDepositPercent(BigDecimal depositPercent) { this.depositPercent = depositPercent; }

    public BigDecimal getCurrentDepositAmount() { return currentDepositAmount; }
    public void setCurrentDepositAmount(BigDecimal currentDepositAmount) { this.currentDepositAmount = currentDepositAmount; }

    public Timestamp getStartTime() { return startTime; }
    public void setStartTime(Timestamp startTime) { this.startTime = startTime; }

    public Timestamp getEndTime() { return endTime; }
    public void setEndTime(Timestamp endTime) { this.endTime = endTime; }

    public String getAuctionStatus() { return auctionStatus; }
    public void setAuctionStatus(String auctionStatus) { this.auctionStatus = auctionStatus; }

    public Integer getWinnerOrderId() { return winnerOrderId; }
    public void setWinnerOrderId(Integer winnerOrderId) { this.winnerOrderId = winnerOrderId; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}